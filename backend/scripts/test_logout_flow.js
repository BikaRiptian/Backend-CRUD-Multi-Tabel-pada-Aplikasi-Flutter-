const http = require('http');

function request(method, path, body, headers = {}) {
  const data = body ? JSON.stringify(body) : null;
  const options = {
    hostname: 'localhost',
    port: 3000,
    path,
    method,
    headers: Object.assign({ 'Content-Type': 'application/json' }, headers),
  };
  return new Promise((resolve, reject) => {
    const req = http.request(options, (res) => {
      let chunks = '';
      res.on('data', (chunk) => chunks += chunk);
      res.on('end', () => resolve({ status: res.statusCode, body: chunks }));
    });
    req.on('error', (e) => reject(e));
    if (data) req.write(data);
    req.end();
  });
}

(async function() {
  const basePath = '/api';
  const email = 'test_flow@local';
  try {
    // Register
    console.log('Registering...');
    await request('POST', `${basePath}/auth/register`, { name: 'FlowUser', email, password: 'flowpass' });
    console.log('Login...');
    const loginRes = await request('POST', `${basePath}/auth/login`, { email, password: 'flowpass' });
    const loginJson = JSON.parse(loginRes.body || '{}');
    console.log('Login response:', loginJson);
    const token = loginJson.token;
    if (!token) {
      console.error('Login failed or no token returned');
      process.exit(1);
    }
    // profile should succeed
    const profileRes = await request('GET', `${basePath}/users/profile`, null, { Authorization: `Bearer ${token}` });
    console.log('Profile status (should be 200):', profileRes.status);
    // logout
    const logoutRes = await request('POST', `${basePath}/auth/logout`, null, { Authorization: `Bearer ${token}` });
    console.log('Logout status (should be 200):', logoutRes.status);
    // profile should now fail with 401
    const profileRes2 = await request('GET', `${basePath}/users/profile`, null, { Authorization: `Bearer ${token}` });
    console.log('Profile after logout status (should be 401):', profileRes2.status);
  } catch (err) {
    console.error('Error during flow test', err);
  }
})();
