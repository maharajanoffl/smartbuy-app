const router = require('express').Router();
const { fetchAmazon }       = require('../services/amazonService');
const { fetchAllPlatforms } = require('../services/serpService');
const { fetchEbay }         = require('../services/ebayService');
const { analyzeWithAI }     = require('../services/geminiService');

router.post('/search', async (req, res) => {
  try {
    const { query, region = 'IN' } = req.body;

    if (!query || query.trim().length < 2) {
      return res.status(400).json({ error: 'Valid query required' });
    }

    console.log(`\n🔍 Search: "${query}" | Region: ${region}`);

    // Fetch from all platforms in parallel
    const [amazonRes, serpRes, ebayRes] = await Promise.allSettled([
      fetchAmazon(query),
      fetchAllPlatforms(query),
      region === 'GLOBAL' ? fetchEbay(query) : Promise.resolve([]),
    ]);

    const amazon = amazonRes.status === 'fulfilled' ? amazonRes.value : [];
    const serp   = serpRes.status   === 'fulfilled' ? serpRes.value   : [];
    const ebay   = ebayRes.status   === 'fulfilled' ? ebayRes.value   : [];

    // Remove Amazon duplicates from serp results
    const serpFiltered = serp.filter(p =>
      !p.platform.toLowerCase().includes('amazon')
    );

    const allProducts = [...amazon, ...serpFiltered, ...ebay];
    console.log(`✅ Amazon:${amazon.length} | Others:${serpFiltered.length} | eBay:${ebay.length}`);

    if (allProducts.length === 0) {
      return res.status(404).json({
        error: 'No products found. Try different keywords.'
      });
    }

    // AI analysis
    console.log('🤖 AI analyzing...');
    const result = await analyzeWithAI(query, allProducts, region);
    console.log('✅ Done!\n');

    res.json({ success: true, data: result });

  } catch (err) {
    console.error('❌ Error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
