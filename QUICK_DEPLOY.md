# 🚀 Quick Deploy: CRM to Netlify + Heroku

## ⚡ **5-Minute Deployment**

### **Step 1: Install Tools**
```bash
# Install Heroku CLI
# Download from: https://devcenter.heroku.com/articles/heroku-cli

# Install Netlify CLI
npm install -g netlify-cli
```

### **Step 2: Deploy Everything at Once**
```powershell
# Run the automated deployment script
.\deploy-cloud.ps1 both
```

**That's it!** The script will:
- ✅ Check prerequisites
- ✅ Create Heroku app
- ✅ Add PostgreSQL database
- ✅ Deploy backend
- ✅ Deploy frontend to Netlify
- ✅ Configure everything automatically

---

## 🔧 **Manual Deployment (Step by Step)**

### **Backend → Heroku**

1. **Login to Heroku:**
   ```bash
   heroku login
   ```

2. **Create app:**
   ```bash
   cd backend
   heroku create your-crm-name
   ```

3. **Add database:**
   ```bash
   heroku addons:create heroku-postgresql:mini
   ```

4. **Set environment variables:**
   ```bash
   heroku config:set NODE_ENV=production
   heroku config:set META_API_KEY=your_api_key
   heroku config:set JWT_SECRET=your_secret_key
   ```

5. **Deploy:**
   ```bash
   git subtree push --prefix=backend heroku main
   ```

### **Frontend → Netlify**

1. **Go to [Netlify](https://netlify.com)**

2. **Click "New site from Git"**

3. **Connect GitHub repository**

4. **Configure build:**
   - Build command: `npm run build`
   - Publish directory: `dist`
   - Base directory: `frontend`

5. **Set environment variable:**
   - `REACT_APP_API_URL` = `https://your-heroku-app.herokuapp.com`

6. **Deploy!**

---

## 🌐 **Your URLs After Deployment**

- **Frontend:** `https://your-site.netlify.app`
- **Backend:** `https://your-app.herokuapp.com`
- **Database:** Heroku Postgres (managed)

---

## 🚨 **Common Issues**

### **CORS Error?**
Update backend CORS in `backend/index.js`:
```javascript
app.use(cors({
  origin: ['https://your-site.netlify.app', 'http://localhost:3000'],
  credentials: true
}));
```

### **Database Connection Failed?**
Check Heroku logs:
```bash
heroku logs --tail
```

### **Frontend Build Failed?**
Check Netlify build logs in the dashboard.

---

## 💰 **Costs**
- **Netlify:** Free (100GB/month)
- **Heroku:** $7/month (Basic dyno)
- **Database:** Free with Heroku Postgres mini

---

## 🎯 **Next Steps**
1. Test your deployed app
2. Set up custom domain (optional)
3. Configure monitoring
4. Set up CI/CD pipeline

**Need help?** Check the full `CLOUD_DEPLOYMENT.md` guide!
