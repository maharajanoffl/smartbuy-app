const Anthropic = require('@anthropic-ai/sdk');
const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });

async function analyzeWithAI(query, products, region = 'IN') {
  const regionLabel = region === 'GLOBAL' ? 'Global (USD/GBP/EUR)' : 'India (INR)';

  const prompt = `You are a smart e-commerce product comparison AI for ${regionLabel} shoppers.

Real product data:
${JSON.stringify(products.slice(0, 10), null, 2)}

Query: "${query}" | Region: ${regionLabel}

Return ONLY valid JSON (no markdown):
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

  const msg  = await client.messages.create({
    model: 'claude-3-5-sonnet-20241022', max_tokens: 2000,
    messages: [{ role: 'user', content: prompt }]
  });
  const text = msg.content[0].text.replace(/```json|```/g, '').trim();
  return JSON.parse(text);
}

module.exports = { analyzeWithAI };
