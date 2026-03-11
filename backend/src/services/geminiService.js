const { GoogleGenerativeAI } = require('@google/generative-ai');

const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

async function analyzeWithAI(query, products, region = 'IN') {
  const regionLabel = region === 'GLOBAL' ? 'Global (USD/GBP/EUR)' : 'India (INR)';

  const prompt = `You are a smart e-commerce product comparison AI for ${regionLabel} shoppers.

Real product data:
${JSON.stringify(products.slice(0, 10), null, 2)}

Query: "${query}" | Region: ${regionLabel}

Return ONLY valid JSON (no markdown, no code fences):
{
  "summary": "2-3 sentences: best platform and why, mention price difference",
  "winner": {
    "platform": "Best platform",
    "emoji": "emoji",
    "price": "price with currency",
    "save": "savings vs highest",
    "title": "Full product name",
    "sub": "Key reason"
  },
  "products": [
    {
      "platform": "Amazon",
      "emoji": "📦",
      "name": "name",
      "variant": "variant",
      "price": "price",
      "original": "MRP",
      "discount": "XX%",
      "rating": "4.3",
      "reviews": "45K",
      "delivery": "2 Days",
      "score": 88,
      "scoreLabel": "GOOD",
      "pros": ["Pro 1"],
      "cons": ["Con 1"],
      "link": ""
    }
  ]
}
Score: price(40%) + rating(30%) + delivery(20%) + offers(10%).
Sort by score desc. Return ONLY JSON.`;

  const model = genAI.getGenerativeModel({ model: 'gemini-2.0-flash' });

  try {
    const result = await model.generateContent(prompt);
    const response = result.response;
    const text = response.text().replace(/```json|```/g, '').trim();
    return JSON.parse(text);
  } catch (err) {
    console.warn('⚠️ Gemini AI failed (likely rate limit). Using fallback:', err.message);
    const best = products[0] || {};
    return {
      summary: "AI analysis is currently unavailable (rate limit exceeded), but here are your search results.",
      winner: {
        platform: best.platform || "Unknown",
        emoji: best.emoji || "🌐",
        price: best.price || "N/A",
        save: "",
        title: best.name || "Best Match",
        sub: "Based on search rank"
      },
      products: products.map(p => ({
        platform: p.platform,
        emoji: p.emoji,
        name: p.name,
        variant: "",
        price: p.price,
        original: p.price,
        discount: "",
        rating: p.rating,
        reviews: p.reviews,
        delivery: p.delivery,
        score: 80,
        scoreLabel: "GOOD",
        pros: ["Found in search"],
        cons: [],
        link: p.link
      })).slice(0, 10)
    };
  }
}

module.exports = { analyzeWithAI };
