Backend folder for Foodia.

Setup:
1. Ensure MySQL is running and create a database (or use db_init.sql):
   - mysql -u root -p < src/db_init.sql

2. Copy `.env.example` to `.env` and update DB credentials:
   - DB_HOST, DB_USER, DB_PASSWORD, DB_NAME, JWT_SECRET, PORT

3. Install dependencies and run server:
   ```bash
   cd backend
   npm install
   npm run dev
   ```

API endpoints overview:
- POST /api/auth/register {name, email, password}
- POST /api/auth/login {email, password} -> returns {token, user}
- GET /api/users/profile (protected, requires 'Authorization: Bearer <token>')
- GET /api/products
- GET /api/products/:id
- POST /api/products (protected)
- PUT /api/products/:id (protected, owner only)
- DELETE /api/products/:id (protected, owner only)

Notes:
- All protected endpoints require a valid JWT token in Authorization header.
