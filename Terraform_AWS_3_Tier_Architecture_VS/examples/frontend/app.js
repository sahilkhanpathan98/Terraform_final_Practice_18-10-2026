// Load config.js before app.js
async function fetchProducts() {
  const response = await fetch(`${window.APP_CONFIG.API_BASE_URL}/products`, {
    headers: { Accept: "application/json" }
  });
  if (!response.ok) throw new Error(`API returned ${response.status}`);
  return response.json();
}
// Example: fetchProducts().then(console.log).catch(console.error);
