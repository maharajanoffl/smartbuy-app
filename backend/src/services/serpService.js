const axios = require('axios');

const PLATFORM_MAP = {
  'flipkart':       { name: 'Flipkart',       emoji: '🛍️' },
  'meesho':         { name: 'Meesho',         emoji: '💜' },
  'myntra':         { name: 'Myntra',         emoji: '👗' },
  'nykaa':          { name: 'Nykaa',          emoji: '💄' },
  'ajio':           { name: 'AJIO',           emoji: '🔷' },
  'tatacliq':       { name: 'Tata CLiQ',      emoji: '🏷️' },
  'croma':          { name: 'Croma',          emoji: '🟢' },
  'reliancedigital':{ name: 'Reliance Digital',emoji: '🔵' },
  'snapdeal':       { name: 'Snapdeal',       emoji: '🔴' },
  'jiomart':        { name: 'JioMart',        emoji: '📲' },
  'walmart':        { name: 'Walmart',        emoji: '🟡' },
  'bestbuy':        { name: 'Best Buy',       emoji: '🔵' },
  'target':         { name: 'Target',         emoji: '🎯' },
};

async function fetchAllPlatforms(keyword) {
  if (!process.env.SERPAPI_KEY) {
    console.log('⚠️  SERPAPI_KEY not set — skipping');
    return [];
  }
  try {
    const res = await axios.get('https://serpapi.com/search', {
      params: {
        engine:  'google_shopping',
        q:       keyword,
        api_key: process.env.SERPAPI_KEY,
        gl:      'in',
        hl:      'en',
        num:     20,
      },
      timeout: 10000,
    });

    const items = res.data.shopping_results || [];
    console.log(`SerpAPI returned ${items.length} shopping_results`);
    const seen  = new Set();
    const results = [];

    for (const item of items) {
      const src = (item.source || '').toLowerCase().replace(/\s/g, '');
      let info  = { name: item.source || 'Unknown', emoji: '🌐' }; // Fallback info
      for (const [key, val] of Object.entries(PLATFORM_MAP)) {
        if (src.includes(key)) { info = val; break; }
      }
      
      // We don't want to show multiple results from the exactly same store for the same product, 
      // but if the fallback is entirely 'Unknown', seen.has might block everything.
      const storeKey = info.name;
      if (seen.has(storeKey)) continue;
      
      seen.add(storeKey);
      results.push({
        platform: info.name,
        emoji:    info.emoji,
        name:     item.title   || keyword,
        price:    item.price   || 'N/A',
        rating:   item.rating  ? String(item.rating) : 'N/A',
        reviews:  item.reviews ? String(item.reviews) : 'N/A',
        image:    item.thumbnail || '',
        link:     item.link    || '',
        delivery: '3-5 Days',
      });
    }
    console.log(`Filtered into ${results.length} valid platform results`);
    return results;
  } catch (err) {
    console.error('SerpAPI error:', err.message);
    return [];
  }
}

module.exports = { fetchAllPlatforms };
