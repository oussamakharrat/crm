# ☁️ Cloud Deployment Guide: Netlify + Heroku

This guide will help you deploy your CRM application to:
- **Frontend (React)** → **Netlify** (Free hosting)
- **Backend (Node.js)** → **Heroku** (Free tier available)
- **Database** → **Heroku Postgres** (Free tier available)

## 🚀 **Quick Start Deployment**

### **Step 1: Prepare Your Repository**

1. **Push your code to GitHub:**
   ```bash
   git add .
   git commit -m "Prepare for cloud deployment"
   git push origin main
   ```

2. **Ensure you have these files in your repo:**
   - ✅ `netlify.toml` (frontend config)
   - ✅ `Procfile` (backend config)
   - ✅ `app.json` (Heroku config)
   - ✅ Updated `backend/config/db.js` (PostgreSQL support)

### **Step 2: Deploy Backend to Heroku**

1. **Install Heroku CLI:**
   ```bash
   # Windows (with chocolatey)
   choco install heroku
   
   # Or download from: https://devcenter.heroku.com/articles/heroku-cli
   ```

2. **Login to Heroku:**
   ```bash
   heroku login
   ```

3. **Create Heroku app:**
   ```bash
   cd backend
   heroku create your-crm-backend-name
   ```

4. **Set environment variables:**
   ```bash
   heroku config:set NODE_ENV=production
   heroku config:set META_API_KEY=your_meta_api_key_here
   heroku config:set JWT_SECRET=your_super_secret_jwt_key
   ```

5. **Add PostgreSQL database:**
   ```bash
   heroku addons:create heroku-postgresql:mini
   ```

6. **Deploy:**
   ```bash
   git subtree push --prefix=backend heroku main
   ```

### **Step 3: Deploy Frontend to Netlify**

1. **Go to [Netlify](https://netlify.com) and sign up/login**

2. **Connect your GitHub repository:**
   - Click "New site from Git"
   - Choose GitHub
   - Select your CRM repository

3. **Configure build settings:**
   - **Build command:** `npm run build`
   - **Publish directory:** `dist`
   - **Base directory:** `frontend`

4. **Set environment variables:**
   - Go to Site settings → Environment variables
   - Add: `REACT_APP_API_URL` = `https://your-heroku-app.herokuapp.com`

5. **Deploy!** Netlify will automatically build and deploy your site.

## 🔧 **Detailed Configuration**

### **Frontend Environment Variables**

Create a `.env` file in your `frontend` directory:

```env
# Development
REACT_APP_API_URL=http://localhost:5000

# Production (update with your Heroku URL)
REACT_APP_API_URL=https://your-heroku-app.herokuapp.com
```

### **Backend Environment Variables**

Your Heroku app will automatically get:
- `DATABASE_URL` (from PostgreSQL addon)
- `PORT` (Heroku sets this)
- `NODE_ENV=production`

You need to set:
```bash
heroku config:set META_API_KEY=your_actual_api_key
heroku config:set JWT_SECRET=your_secure_jwt_secret
```

## 📱 **Alternative Platforms**

### **Option 1: Vercel (Frontend) + Railway (Backend)**

**Vercel (Frontend):**
- Similar to Netlify
- Excellent React support
- Automatic deployments

**Railway (Backend):**
- Modern alternative to Heroku
- Better free tier
- PostgreSQL included

### **Option 2: Render (Full Stack)**

**Render:**
- Deploy both frontend and backend
- Free PostgreSQL database
- Automatic deployments from Git

### **Option 3: DigitalOcean App Platform**

**DigitalOcean:**
- Managed containers
- PostgreSQL databases
- More control over infrastructure

## 🗄️ **Database Migration (MySQL → PostgreSQL)**

Since Heroku uses PostgreSQL, you'll need to:

1. **Install PostgreSQL locally for testing:**
   ```bash
   # Windows: Download from postgresql.org
   # Mac: brew install postgresql
   # Ubuntu: sudo apt install postgresql
   ```

2. **Create migration scripts** (if needed):
   ```sql
   -- Example: Convert MySQL syntax to PostgreSQL
   -- MySQL: AUTO_INCREMENT → PostgreSQL: SERIAL
   -- MySQL: DATETIME → PostgreSQL: TIMESTAMP
   ```

3. **Test locally first:**
   ```bash
   # Set DATABASE_URL locally
   export DATABASE_URL="postgresql://user:password@localhost:5432/crmdb"
   npm start
   ```

## 🔒 **Security & Environment Variables**

### **Never Commit These Files:**
- `.env`
- `.env.local`
- `.env.production`
- `node_modules/`

### **Use Platform Environment Variables:**
- **Netlify:** Site settings → Environment variables
- **Heroku:** `heroku config:set KEY=value`

### **Required Environment Variables:**
```bash
# Backend (Heroku)
NODE_ENV=production
META_API_KEY=your_api_key
JWT_SECRET=your_jwt_secret

# Frontend (Netlify)
REACT_APP_API_URL=https://your-backend.herokuapp.com
```

## 🚨 **Common Issues & Solutions**

### **1. CORS Errors**
**Problem:** Frontend can't connect to backend
**Solution:** Update CORS settings in backend

```javascript
// backend/index.js
app.use(cors({
  origin: ['https://your-netlify-site.netlify.app', 'http://localhost:3000'],
  credentials: true
}));
```

### **2. Database Connection Issues**
**Problem:** Can't connect to PostgreSQL
**Solution:** Check DATABASE_URL and SSL settings

```javascript
// backend/config/db.js
ssl: {
  rejectUnauthorized: false // Required for Heroku
}
```

### **3. Build Failures**
**Problem:** Frontend build fails on Netlify
**Solution:** Check Node.js version and build command

```toml
# netlify.toml
[build.environment]
  NODE_VERSION = "18"
```

### **4. API Endpoints Not Found**
**Problem:** 404 errors on API calls
**Solution:** Check REACT_APP_API_URL and backend routes

## 📊 **Monitoring & Maintenance**

### **Heroku Commands:**
```bash
# View logs
heroku logs --tail

# Check app status
heroku ps

# Restart app
heroku restart

# Scale dynos
heroku ps:scale web=1
```

### **Netlify Commands:**
```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy from CLI
netlify deploy

# View site info
netlify status
```

## 💰 **Costs & Free Tiers**

### **Netlify (Frontend):**
- ✅ **Free:** 100GB bandwidth/month, unlimited sites
- 💰 **Pro:** $19/month for more features

### **Heroku (Backend):**
- ✅ **Free:** 550-1000 dyno hours/month
- ⚠️ **Note:** Free tier discontinued, consider alternatives
- 💰 **Basic:** $7/month for always-on dyno

### **Alternative Free Options:**
- **Railway:** $5 credit/month (generous free tier)
- **Render:** Free tier available
- **Vercel:** Generous free tier

## 🚀 **Deployment Checklist**

- [ ] Code pushed to GitHub
- [ ] Backend deployed to Heroku
- [ ] PostgreSQL database created
- [ ] Environment variables set
- [ ] Frontend deployed to Netlify
- [ ] API URL configured in frontend
- [ ] CORS settings updated
- [ ] Database connection tested
- [ ] Authentication working
- [ ] File uploads working
- [ ] SSL certificates active
- [ ] Domain configured (optional)

## 🔄 **Continuous Deployment**

### **Automatic Deployments:**
- **Netlify:** Deploys on every Git push
- **Heroku:** Deploy with `git push heroku main`

### **Branch Deployments:**
- **Netlify:** Preview deployments for pull requests
- **Heroku:** Create staging apps for different branches

## 📞 **Getting Help**

### **Platform Documentation:**
- [Netlify Docs](https://docs.netlify.com/)
- [Heroku Docs](https://devcenter.heroku.com/)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)

### **Common Issues:**
1. Check platform logs first
2. Verify environment variables
3. Test database connections
4. Check CORS settings
5. Verify API endpoints

---

**Happy Cloud Deploying! ☁️✨**
