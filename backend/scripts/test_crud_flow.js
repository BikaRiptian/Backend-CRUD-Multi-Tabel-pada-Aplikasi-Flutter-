const http = require('http');

function request(options, body) {
  return new Promise((resolve, reject) => {
    const req = http.request(options, (res) => {
      let buf = '';
      res.on('data', (d) => buf += d);
      res.on('end', () => {
        let json = null;
        try { json = JSON.parse(buf); } catch (e) { json = buf; }
        resolve({ status: res.statusCode, headers: res.headers, body: json });
      });
    });
    req.on('error', (e) => reject(e));
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

(async () => {
  try {
    const base = { hostname: '127.0.0.1', port: 3000 };

    console.log('Login...');
    const loginRes = await request({ ...base, path: '/api/auth/login', method: 'POST', headers: { 'Content-Type': 'application/json' }}, { email: 'admin@foodia.local', password: 'admin123' });
    console.log('Login:', loginRes.status, loginRes.body);
    if (loginRes.status !== 200) return console.error('Login failed');
    const token = loginRes.body.token;

    console.log('Create product...');
    const createRes = await request({ ...base, path: '/api/products', method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }}, { name: 'Test Product', description: 'From script', price: 12.34 });
    console.log('Create:', createRes.status, createRes.body);
    if (createRes.status !== 201) return console.error('Create failed');
    const prodId = createRes.body.id;

    console.log('Update product...');
    const updateRes = await request({ ...base, path: `/api/products/${prodId}`, method: 'PUT', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }}, { name: 'Test Product Updated', description: 'Updated', price: 9.99 });
    console.log('Update:', updateRes.status, updateRes.body);

    console.log('Get product detail...');
    const getRes = await request({ ...base, path: `/api/products/${prodId}`, method: 'GET', headers: { 'Content-Type': 'application/json' }});
    console.log('Get detail:', getRes.status, getRes.body);

    console.log('Delete product...');
    const deleteRes = await request({ ...base, path: `/api/products/${prodId}`, method: 'DELETE', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }});
    console.log('Delete:', deleteRes.status, deleteRes.body);

    console.log('Fetch profile...');
    const profileRes = await request({ ...base, path: '/api/users/profile', method: 'GET', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }});
    console.log('Profile:', profileRes.status, profileRes.body);

    console.log('Update profile...');
    const updateProfileRes = await request({ ...base, path: '/api/users/profile', method: 'PUT', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }}, { name: 'Admin (Script)', email: 'admin@foodia.local', password: 'admin123' });
    console.log('Update profile:', updateProfileRes.status, updateProfileRes.body);

    console.log('Done');
  } catch (e) {
    console.error('Error in flow', e);
  }
})();
