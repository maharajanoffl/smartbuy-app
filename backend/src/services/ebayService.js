const axios = require('axios');

let ebayToken     = null;
let tokenExpiry   = 0;

async function getEbayToken() {
  if (ebayToken && Date.now() < tokenExpiry) return ebayToken;

  const res = await axios.post(
    'https://api.ebay.com/identity/v1/oauth2/token',
    'grant_type=client_credentials&scope=https://api.ebay.com/oauth/api_scope',
    {
      auth: {
        username: process.env.EBAY_APP_ID,
        password: process.env.EBAY_CLIENT_SECRET,
      },
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      timeout: 8000,
    }
  );
  ebayToken   = res.data.access_token;
  tokenExpiry = Date.now() + (res.data.expires_in - 60) * 1000;
  return ebayToken;
}

async function fetchEbay(keyword) {
  if (!process.env.EBAY_APP_ID || !process.env.EBAY_CLIENT_SECRET) {
    console.log('⚠️  eBay API keys not set — skipping');
    return [];
  }
  try {
    const token = await getEbayToken();
    const res   = await axios.get(
      'https://api.ebay.com/buy/browse/v1/item_summary/search',
      {
        params:  { q: keyword, limit: 4 },
        headers: { Authorization: `Bearer ${token}` },
        timeout: 10000,
      }
    );

    return (res.data.itemSummaries || []).map(item => ({
      platform: 'eBay',
      emoji:    '🌐',
      name:     item.title,
      price:    `${item.price?.value} ${item.price?.currency}`,
      rating:   item.sellerFeedbackPercentage || 'N/A',
      reviews:  String(item.sellerFeedbackScore || 0),
      delivery: item.shippingOptions?.[0]?.shippingCostType === 'FREE'
                ? 'Free Shipping' : 'Shipping available',
      link:     item.itemWebUrl || '',
      image:    item.image?.imageUrl || '',
    }));
  } catch (err) {
    console.error('eBay API error:', err.message);
    return [];
  }
}

module.exports = { fetchEbay };
