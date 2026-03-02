// Amazon Product Advertising API v5
// Docs: webservices.amazon.in/paapi5/documentation
// NOTE: Requires affiliate account approval (3-7 days)

async function fetchAmazon(keyword) {
  if (!process.env.AMAZON_ACCESS_KEY || !process.env.AMAZON_SECRET_KEY) {
    console.log('⚠️  Amazon PA API keys not set — skipping');
    return [];
  }
  try {
    // Install: npm install paapi5-nodejs-sdk
    const ProductAdvertisingAPIv1 = require('paapi5-nodejs-sdk');
    const client = ProductAdvertisingAPIv1.ApiClient.instance;
    client.accessKey  = process.env.AMAZON_ACCESS_KEY;
    client.secretKey  = process.env.AMAZON_SECRET_KEY;
    client.host       = 'webservices.amazon.in';
    client.region     = process.env.AMAZON_REGION || 'eu-west-1';

    const api     = new ProductAdvertisingAPIv1.DefaultApi();
    const request = new ProductAdvertisingAPIv1.SearchItemsRequest();
    request.PartnerTag  = process.env.AMAZON_PARTNER_TAG;
    request.PartnerType = 'Associates';
    request.Keywords    = keyword;
    request.SearchIndex = 'All';
    request.ItemCount   = 3;
    request.Resources   = [
      'ItemInfo.Title',
      'Offers.Listings.Price',
      'Offers.Listings.DeliveryInfo.IsPrimeEligible',
      'CustomerReviews.StarRating',
      'CustomerReviews.Count',
      'Images.Primary.Medium',
    ];

    return new Promise((resolve) => {
      api.searchItems(request, (err, data) => {
        if (err || !data?.SearchResult?.Items) return resolve([]);
        const products = data.SearchResult.Items.map(item => ({
          platform: 'Amazon',
          emoji:    '📦',
          name:     item.ItemInfo?.Title?.DisplayValue || keyword,
          price:    item.Offers?.Listings?.[0]?.Price?.DisplayAmount || 'N/A',
          rating:   item.CustomerReviews?.StarRating?.DisplayValue  || 'N/A',
          reviews:  String(item.CustomerReviews?.Count || 0),
          delivery: item.Offers?.Listings?.[0]?.DeliveryInfo?.IsPrimeEligible
                    ? 'Prime - 1-2 Days' : '3-5 Days',
          link:     `https://www.amazon.in/dp/${item.ASIN}?tag=${process.env.AMAZON_PARTNER_TAG}`,
          image:    item.Images?.Primary?.Medium?.URL || '',
        }));
        resolve(products);
      });
    });
  } catch (err) {
    console.error('Amazon PA API error:', err.message);
    return [];
  }
}

module.exports = { fetchAmazon };
