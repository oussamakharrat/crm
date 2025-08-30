# 🚀 Vercel Fullstack Deployment Guide

This guide will help you deploy your CRM application to Vercel as a fullstack application with:
- **Frontend (React)** → Vercel Static Hosting
- **Backend (Node.js)** → Vercel Serverless Functions
- **Database** → External PostgreSQL (PlanetScale, Supabase, etc.)

## 📋 **Prerequisites**

1. **Vercel Account:** Sign up at [vercel.com](https://vercel.com)
2. **Vercel CLI:** Install with `npm i -g vercel`
3. **GitHub Repository:** Your code must be on GitHub
4. **PostgreSQL Database:** External database service

## 🗄️ **Database Setup (Required)**

Since Vercel doesn't provide persistent databases, you need an external one:

### **Option 1: PlanetScale (Recommended - Free)**
1. Go to [planetscale.com](https://planetscale.com)
2. Create account and new database
3. Get connection string
4. Set as `DATABASE_URL` in Vercel

### **Option 2: Supabase (Free)**
1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Get connection string from Settings → Database
4. Set as `DATABASE_URL` in Vercel

### **Option 3: Railway (Free)**
1. Go to [railway.app](https://railway.app)
2. Create PostgreSQL database
3. Get connection string
4. Set as `DATABASE_URL` in Vercel

## 🚀 **Quick Deployment**

### **Step 1: Install Vercel CLI**
```bash
npm install -g vercel
```

### **Step 2: Login to Vercel**
```bash
vercel login
```

### **Step 3: Deploy**
```bash
# From project root
vercel

# Follow the prompts:
# - Set up and deploy: Yes
# - Which scope: Your account
# - Link to existing project: No
# - Project name: crm-app
# - Directory: ./
# - Override settings: No
```

### **Step 4: Set Environment Variables**
```bash
vercel env add DATABASE_URL
vercel env add JWT_SECRET
vercel env add META_API_KEY
vercel env add NODE_ENV production
```

### **Step 5: Deploy to Production**
```bash
vercel --prod
```

## 🔧 **Manual Deployment Steps**

### **1. Prepare Your Repository**

Ensure these files exist:
- ✅ `vercel.json` - Vercel configuration
- ✅ `api/index.js` - API route handler
- ✅ Updated `backend/index.js` - Serverless compatible
- ✅ Updated `frontend/vite.config.js` - Build optimization

### **2. Database Migration**

Since you're moving from MySQL to PostgreSQL:

1. **Export your current data:**
   ```bash
   mysqldump -u root -p crmdb > crmdb_backup.sql
   ```

2. **Create PostgreSQL database** (using your chosen provider)

3. **Import data** (you may need to convert MySQL syntax to PostgreSQL)

4. **Test connection** locally:
   ```bash
   export DATABASE_URL="postgresql://user:password@host:port/database"
   npm run dev
   ```

### **3. Environment Variables**

Set these in Vercel dashboard or CLI:

```bash
# Required
DATABASE_URL=postgresql://user:password@host:port/database
JWT_SECRET=your_super_secret_jwt_key
NODE_ENV=production

# Optional
META_API_KEY=your_meta_api_key
```

### **4. Deploy to Vercel**

```bash
# Initial deployment
vercel

# Set environment variables
vercel env add DATABASE_URL
vercel env add JWT_SECRET
vercel env add NODE_ENV

# Deploy to production
vercel --prod
```

## 🌐 **Your URLs After Deployment**

- **Frontend:** `https://your-app.vercel.app`
- **Backend API:** `https://your-app.vercel.app/api`
- **Database:** Your external PostgreSQL service

## 🔒 **Security Configuration**

### **CORS Settings**
Update `backend/index.js` with your Vercel domain:

```javascript
app.use(cors({
  origin: process.env.NODE_ENV === 'production' 
    ? ['https://your-app.vercel.app', 'http://localhost:3000']
    : true,
  credentials: true
}));
```

### **Environment Variables**
- Never commit `.env` files
- Use Vercel's environment variable system
- Rotate secrets regularly

## 🚨 **Common Issues & Solutions**

### **1. Database Connection Failed**
**Problem:** Can't connect to PostgreSQL
**Solution:** 
- Check `DATABASE_URL` format
- Verify database is accessible
- Check SSL settings

### **2. CORS Errors**
**Problem:** Frontend can't connect to backend
**Solution:** Update CORS origin in `backend/index.js`

### **3. Build Failures**
**Problem:** Frontend build fails
**Solution:** 
- Check Node.js version compatibility
- Verify all dependencies are installed
- Check build script in `package.json`

### **4. API Routes Not Found**
**Problem:** 404 errors on API calls
**Solution:** Verify `vercel.json` routing configuration

## 📊 **Monitoring & Maintenance**

### **Vercel Dashboard**
- View deployments
- Check function logs
- Monitor performance
- Set up alerts

### **CLI Commands**
```bash
# View deployment status
vercel ls

# View logs
vercel logs

# Check environment variables
vercel env ls

# Redeploy
vercel --prod
```

## 💰 **Costs**

- **Vercel Hobby:** Free (100GB bandwidth/month, 100 serverless function executions/day)
- **Vercel Pro:** $20/month (unlimited bandwidth, 1000 function executions/day)
- **Database:** Depends on provider (PlanetScale: Free, Supabase: Free, Railway: $5 credit/month)

## 🔄 **Continuous Deployment**

### **Automatic Deployments**
- Vercel automatically deploys on every Git push
- Preview deployments for pull requests
- Branch deployments for testing

### **Custom Domains**
- Add custom domain in Vercel dashboard
- Automatic SSL certificates
- DNS configuration

## 📝 **Deployment Checklist**

- [ ] Code pushed to GitHub
- [ ] External PostgreSQL database created
- [ ] Database connection tested
- [ ] Environment variables configured
- [ ] CORS settings updated
- [ ] Vercel CLI installed and logged in
- [ ] Initial deployment successful
- [ ] Environment variables set
- [ ] Production deployment successful
- [ ] Frontend and API working
- [ ] Database connection verified
- [ ] Authentication working
- [ ] File uploads working

## 🎯 **Next Steps**

1. **Test your deployed application**
2. **Set up monitoring and alerts**
3. **Configure custom domain**
4. **Set up CI/CD pipeline**
5. **Implement backup strategies**

## 📞 **Getting Help**

### **Vercel Resources:**
- [Vercel Documentation](https://vercel.com/docs)
- [Vercel Community](https://github.com/vercel/vercel/discussions)
- [Vercel Support](https://vercel.com/support)

### **Common Issues:**
1. Check Vercel function logs
2. Verify environment variables
3. Test database connection
4. Check CORS configuration
5. Verify API routes

---

**Happy Vercel Deploying! 🚀✨**
