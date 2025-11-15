import mysql from 'mysql2';
import dotenv from 'dotenv';

dotenv.config();

// Create MySQL connection pool
const mysqlPool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'crmdb',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Get promise-based pool for direct queries
const pool = mysqlPool.promise();

// Create a unified database interface
// The promise pool already has getConnection(), so we can use it directly
const db = {
  // Direct query methods using the promise pool
  query: (sql, params) => pool.query(sql, params),
  execute: (sql, params) => pool.execute(sql, params),
  
  // Get a connection from the pool (useful for transactions)
  // This uses the promise pool's native getConnection method
  getConnection: () => pool.getConnection(),
  
  // Close all connections
  end: () => pool.end()
};

export default db;

