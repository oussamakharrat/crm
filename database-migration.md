# 🗄️ Database Migration: MySQL → PostgreSQL

Since Vercel requires an external database and PostgreSQL is more suitable for serverless environments, you'll need to migrate your MySQL database to PostgreSQL.

## 📋 **Migration Options**

### **Option 1: Automated Migration (Recommended)**

#### **Using pgloader (Linux/Mac)**
```bash
# Install pgloader
sudo apt install pgloader  # Ubuntu/Debian
brew install pgloader      # macOS

# Create migration script
pgloader mysql://user:password@localhost/crmdb postgresql://user:password@localhost/crmdb
```

#### **Using AWS DMS (Windows)**
1. Set up AWS DMS
2. Create replication instance
3. Configure source (MySQL) and target (PostgreSQL)
4. Run migration

### **Option 2: Manual Migration**

#### **Step 1: Export MySQL Data**
```bash
# Export structure and data
mysqldump -u root -p --routines --triggers crmdb > crmdb_full.sql

# Export only structure
mysqldump -u root -p --no-data --routines --triggers crmdb > crmdb_structure.sql

# Export only data
mysqldump -u root -p --no-create-info crmdb > crmdb_data.sql
```

#### **Step 2: Convert SQL Syntax**

**Common conversions needed:**

| MySQL | PostgreSQL | Notes |
|-------|------------|-------|
| `AUTO_INCREMENT` | `SERIAL` | Primary key auto-increment |
| `DATETIME` | `TIMESTAMP` | Date/time fields |
| `INT` | `INTEGER` | Integer types |
| `VARCHAR(255)` | `VARCHAR(255)` | Same |
| `TEXT` | `TEXT` | Same |
| `BOOLEAN` | `BOOLEAN` | Same |
| `JSON` | `JSONB` | Better JSON support |

#### **Step 3: Create PostgreSQL Database**

**Using PlanetScale:**
1. Go to [planetscale.com](https://planetscale.com)
2. Create new database
3. Get connection string

**Using Supabase:**
1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Get connection string from Settings → Database

**Using Railway:**
1. Go to [railway.app](https://railway.app)
2. Create PostgreSQL database
3. Get connection string

#### **Step 4: Import Converted Data**
```bash
# Import structure
psql "postgresql://user:password@host:port/database" < crmdb_structure_converted.sql

# Import data
psql "postgresql://user:password@host:port/database" < crmdb_data_converted.sql
```

## 🔧 **Manual Conversion Examples**

### **Users Table**
```sql
-- MySQL
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- PostgreSQL
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### **Leads Table**
```sql
-- MySQL
CREATE TABLE leads (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(20),
  status ENUM('new', 'contacted', 'qualified', 'lost') DEFAULT 'new',
  assigned_to INT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (assigned_to) REFERENCES users(id)
);

-- PostgreSQL
CREATE TABLE leads (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(20),
  status VARCHAR(20) CHECK (status IN ('new', 'contacted', 'qualified', 'lost')) DEFAULT 'new',
  assigned_to INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (assigned_to) REFERENCES users(id)
);
```

### **Deals Table**
```sql
-- MySQL
CREATE TABLE deals (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  amount DECIMAL(10,2),
  stage ENUM('prospecting', 'qualification', 'proposal', 'negotiation', 'closed') DEFAULT 'prospecting',
  probability INT DEFAULT 0,
  expected_close_date DATE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- PostgreSQL
CREATE TABLE deals (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  amount DECIMAL(10,2),
  stage VARCHAR(20) CHECK (stage IN ('prospecting', 'qualification', 'proposal', 'negotiation', 'closed')) DEFAULT 'prospecting',
  probability INTEGER DEFAULT 0,
  expected_close_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## 🚨 **Common Issues & Solutions**

### **1. ENUM Types**
**Problem:** MySQL ENUM not supported in PostgreSQL
**Solution:** Use VARCHAR with CHECK constraints

### **2. AUTO_INCREMENT**
**Problem:** MySQL syntax not valid in PostgreSQL
**Solution:** Use SERIAL or BIGSERIAL

### **3. Date/Time Functions**
**Problem:** Different function names
**Solution:** 
- `NOW()` → `CURRENT_TIMESTAMP`
- `CURDATE()` → `CURRENT_DATE`

### **4. String Functions**
**Problem:** Different function names
**Solution:**
- `CONCAT()` → `||` operator
- `SUBSTRING()` → `SUBSTR()`

## 📊 **Testing Migration**

### **Step 1: Test Locally**
```bash
# Set PostgreSQL connection
export DATABASE_URL="postgresql://user:password@localhost:5432/crmdb"

# Test connection
npm run dev
```

### **Step 2: Verify Data**
```sql
-- Check table counts
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM leads;
SELECT COUNT(*) FROM deals;

-- Check sample data
SELECT * FROM users LIMIT 5;
SELECT * FROM leads LIMIT 5;
```

### **Step 3: Test API Endpoints**
```bash
# Test authentication
curl -X POST http://localhost:5000/api/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password"}'

# Test data retrieval
curl -X GET http://localhost:5000/api/leads \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 🔄 **Rollback Plan**

### **Keep MySQL Backup**
```bash
# Keep original MySQL backup
cp crmdb_full.sql crmdb_backup_$(date +%Y%m%d_%H%M%S).sql

# Document current MySQL connection details
echo "MySQL Backup: $(date)" > migration_log.txt
echo "Host: localhost" >> migration_log.txt
echo "Database: crmdb" >> migration_log.txt
echo "User: root" >> migration_log.txt
```

### **Test in Staging First**
1. Set up staging PostgreSQL database
2. Migrate and test thoroughly
3. Only migrate production after validation

## 📝 **Migration Checklist**

- [ ] MySQL backup created
- [ ] PostgreSQL database created
- [ ] SQL syntax converted
- [ ] Structure imported
- [ ] Data imported
- [ ] Data integrity verified
- [ ] API endpoints tested
- [ ] Authentication working
- [ ] All CRUD operations working
- [ ] Rollback plan documented

## 🎯 **Next Steps**

1. **Choose migration method** (automated vs manual)
2. **Set up PostgreSQL database**
3. **Convert and migrate data**
4. **Test thoroughly**
5. **Update Vercel environment variables**
6. **Deploy to Vercel**

---

**Need help?** Check the Vercel deployment guide or PostgreSQL documentation!
