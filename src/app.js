const express = require('express');
const path = require('path');
const morgan = require('morgan');
const { collectDefaultMetrics, register } = require('prom-client');
const logger = require('./utils/logger');
const metricsMiddleware = require('./middleware/metrics');

const app = express();

// ─── Prometheus Default Metrics ──────────────────────────────────
collectDefaultMetrics({ prefix: 'devops_capstone_' });

// ─── View Engine ─────────────────────────────────────────────────
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

// ─── Middleware ──────────────────────────────────────────────────
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// HTTP request logging via Morgan → Winston
app.use(morgan('combined', {
  stream: { write: (message) => logger.http(message.trim()) }
}));

// Custom Prometheus metrics middleware
app.use(metricsMiddleware);

// ─── Routes ─────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.render('index', {
    title: 'DevOps Capstone Project',
    appVersion: process.env.APP_VERSION || '1.0.0',
    environment: process.env.NODE_ENV || 'development',
    hostname: require('os').hostname(),
    uptime: process.uptime()
  });
});

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
    memory: process.memoryUsage()
  });
});

app.get('/api/info', (req, res) => {
  res.json({
    application: 'DevOps Capstone Project',
    version: process.env.APP_VERSION || '1.0.0',
    environment: process.env.NODE_ENV || 'development',
    nodejs: process.version,
    platform: process.platform,
    hostname: require('os').hostname(),
    uptime: `${Math.floor(process.uptime())} seconds`
  });
});

// Prometheus metrics endpoint
app.get('/metrics', async (req, res) => {
  try {
    res.set('Content-Type', register.contentType);
    res.end(await register.metrics());
  } catch (err) {
    logger.error('Error collecting metrics:', err);
    res.status(500).end(err.message);
  }
});

// 404 handler
app.use((req, res) => {
  res.status(404).render('404', { title: '404 - Not Found' });
});

// Global error handler
app.use((err, req, res, next) => {
  logger.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal Server Error' });
});

module.exports = app;
