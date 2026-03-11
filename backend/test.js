const axios = require('axios');
axios.post('http://localhost:3000/api/search', {
  query: 'iPhone 15 Pro',
  region: 'IN'
}).then(console.log).catch(err => console.error(err.message));
