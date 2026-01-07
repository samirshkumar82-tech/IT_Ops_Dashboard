# Railway Deployment Guide for IT Operations Dashboard

This guide provides instructions for deploying the IT Operations Dashboard application to Railway.

## About Railway

Railway is a modern hosting platform that allows you to deploy applications directly from your Git repository. It supports various application types including Python Flask applications.

## Prerequisites

Before deploying to Railway, ensure you have the following:

1. **Railway account** - Sign up at [railway.app](https://railway.app)
2. **Railway CLI** installed (optional but recommended):
   ```bash
   npm install -g @railway/cli
   ```
3. **Git repository** with your code
4. **GitHub account** (recommended for easy deployments)

## Deployment Steps

### Option 1: Deploy via Railway Dashboard (Recommended)

1. Push your code to a GitHub repository
2. Go to [railway.app](https://railway.app) and sign in
3. Click "New Project"
4. Select "Deploy from GitHub repo"
5. Choose your repository containing the IT Operations Dashboard
6. Railway will automatically detect it's a Python application
7. The `railway.json` file will configure the build process
8. Deploy the application

### Option 2: Deploy via Railway CLI

1. Install the Railway CLI:
   ```bash
   npm install -g @railway/cli
   ```

2. Login to Railway:
   ```bash
   railway login
   ```

3. Link your project:
   ```bash
   railway init
   ```

4. Deploy:
   ```bash
   railway up
   ```

### Option 3: Deploy via GitHub Integration

1. Connect your GitHub account in Railway
2. Enable the repository you want to deploy
3. Railway will automatically deploy when you push to your repository

## Configuration

The application is configured to work with Railway's environment:

- The application will listen on the port specified by the `$PORT` environment variable
- Database is configured for ephemeral storage (`/tmp/it_ops.db`)
- The `RAILWAY` environment variable is detected to enable production settings

## Environment Variables

The application recognizes these environment variables:

- `RAILWAY`: Set when running on Railway
- `PORT`: Port number assigned by Railway
- `SECRET_KEY`: Flask secret key (should be set in Railway dashboard for production)

## Database Configuration

The application is configured to use `/tmp/it_ops.db` when running on Railway (ephemeral storage). Note that:

- Data will be lost when the container restarts
- For persistent data, consider adding a PostgreSQL or MySQL addon in Railway
- The database is recreated when the application starts

## Add-ons for Persistence

For persistent data, you can add a PostgreSQL database through Railway:

1. Go to your project in Railway
2. Click "+ New" → "Database"
3. Choose PostgreSQL
4. Update your application to use the database URL provided by Railway

## Accessing Your Application

After deployment:

1. Go to your Railway dashboard
2. Find your project
3. Copy the assigned domain
4. Your application will be accessible at that URL

## Updating Your Application

To update your application:

1. Make changes to your code
2. Commit and push to your connected repository
3. Railway will automatically deploy the new version

## Troubleshooting

If deployment fails:

1. Check that your `requirements.txt` is properly formatted
2. Verify the `Procfile` specifies the correct command
3. Review the build logs in the Railway dashboard
4. Ensure your application listens on the `$PORT` environment variable

## Cost Considerations

Railway offers a free tier with limited resources. For production use, consider upgrading to a paid plan for better performance and reliability.

## Limitations

- Like other PaaS platforms, Railway has ephemeral storage
- Database data will not persist between deployments/restarts
- For production applications with persistent data requirements, consider using a database addon