const request = require('supertest');
const app = require('../src/app');

describe('DevOps Capstone App', () => {
  describe('GET /', () => {
    it('should return 200 and render the home page', async () => {
      const res = await request(app).get('/');
      expect(res.statusCode).toBe(200);
      expect(res.text).toContain('DevOps Capstone Project');
    });
  });

  describe('GET /health', () => {
    it('should return 200 with health status', async () => {
      const res = await request(app).get('/health');
      expect(res.statusCode).toBe(200);
      expect(res.body.status).toBe('healthy');
      expect(res.body).toHaveProperty('uptime');
      expect(res.body).toHaveProperty('timestamp');
      expect(res.body).toHaveProperty('version');
      expect(res.body).toHaveProperty('memory');
    });
  });

  describe('GET /api/info', () => {
    it('should return 200 with application info', async () => {
      const res = await request(app).get('/api/info');
      expect(res.statusCode).toBe(200);
      expect(res.body.application).toBe('DevOps Capstone Project');
      expect(res.body).toHaveProperty('version');
      expect(res.body).toHaveProperty('nodejs');
      expect(res.body).toHaveProperty('hostname');
    });
  });

  describe('GET /metrics', () => {
    it('should return Prometheus metrics', async () => {
      const res = await request(app).get('/metrics');
      expect(res.statusCode).toBe(200);
      expect(res.text).toContain('devops_capstone_');
    });
  });

  describe('GET /nonexistent', () => {
    it('should return 404 for unknown routes', async () => {
      const res = await request(app).get('/nonexistent');
      expect(res.statusCode).toBe(404);
    });
  });
});
