import mysql from 'mysql2';
import pg from 'pg';
import dotenv from 'dotenv';

dotenv.config();

// Check if we're on Vercel/Heroku (PostgreSQL) or local/other (MySQL)
const isVercel = process.env.VERCEL === '1';
const isHeroku = process.env.DATABASE_URL || process.env.NODE_ENV === 'production';
const usePostgreSQL = isVercel || isHeroku;

let pool;

if (usePostgreSQL) {
  // PostgreSQL for Vercel/Heroku
  const { Pool } = pg;
  pool = new Pool({
    connectionString: process.env.DATABASE_URL,
    ssl: {
      rejectUnauthorized: false
    }
  });
} else {
  // MySQL for local development
  pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'crmdb',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
  }).promise();
}

export default pool;

