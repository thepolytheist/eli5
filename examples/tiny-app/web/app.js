document.getElementById('shorten').addEventListener('submit', async (e) => {
  e.preventDefault();
  const url = new FormData(e.target).get('url');
  const res = await fetch('/api/links', { method: 'POST', body: JSON.stringify({ url }) });
  const { code } = await res.json();
  document.getElementById('result').textContent = `${location.origin}/${code}`;
});
