import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

// Custom metrics
const errorRate = new Rate('errors');

// Test configuration
export const options = {
  stages: [
    { duration: '30s', target: 10 },   // Ramp up to 10 users
    { duration: '1m', target: 50 },    // Ramp up to 50 users
    { duration: '2m', target: 50 },    // Stay at 50 users for 2 minutes
    { duration: '30s', target: 100 },  // Spike to 100 users
    { duration: '1m', target: 100 },   // Stay at 100 users
    { duration: '30s', target: 0 },    // Ramp down to 0 users
  ],
  thresholds: {
    'http_req_duration': ['p(95)<500'], // 95% of requests should be below 500ms
    'errors': ['rate<0.1'],              // Error rate should be less than 10%
  },
};

// Base URL - replace with your ALB URL
const BASE_URL = __ENV.API_URL || 'http://your-alb-url.amazonaws.com';

export default function () {
  // Test 1: Health check
  let healthResponse = http.get(`${BASE_URL}/api/health`);
  check(healthResponse, {
    'health check status is 200': (r) => r.status === 200,
  }) || errorRate.add(1);

  sleep(1);

  // Test 2: Get all products
  let getResponse = http.get(`${BASE_URL}/api/products`);
  check(getResponse, {
    'get products status is 200': (r) => r.status === 200,
    'response is JSON': (r) => r.headers['Content-Type'].includes('application/json'),
  }) || errorRate.add(1);

  sleep(1);

  // Test 3: Create a product
  const productData = JSON.stringify({
    name: `Product-${Date.now()}`,
    description: `Test product created by k6 load test`,
    price: Math.random() * 100 + 10,
  });

  const params = {
    headers: {
      'Content-Type': 'application/json',
    },
  };

  let postResponse = http.post(`${BASE_URL}/api/products`, productData, params);
  check(postResponse, {
    'create product status is 201': (r) => r.status === 201,
    'product created': (r) => r.json('id') !== undefined,
  }) || errorRate.add(1);

  sleep(2);
}

export function handleSummary(data) {
  return {
    'load-test-results.json': JSON.stringify(data),
    stdout: textSummary(data, { indent: ' ', enableColors: true }),
  };
}

function textSummary(data, options) {
  const indent = options.indent || '';
  const colors = options.enableColors || false;

  let summary = '\n';
  summary += `${indent}Test Summary\n`;
  summary += `${indent}============\n\n`;
  summary += `${indent}Duration: ${data.state.testRunDurationMs / 1000}s\n`;
  summary += `${indent}Requests: ${data.metrics.http_reqs.values.count}\n`;
  summary += `${indent}Request rate: ${data.metrics.http_reqs.values.rate.toFixed(2)}/s\n\n`;

  summary += `${indent}Response Times:\n`;
  summary += `${indent}  - Min: ${data.metrics.http_req_duration.values.min.toFixed(2)}ms\n`;
  summary += `${indent}  - Avg: ${data.metrics.http_req_duration.values.avg.toFixed(2)}ms\n`;
  summary += `${indent}  - Max: ${data.metrics.http_req_duration.values.max.toFixed(2)}ms\n`;
  summary += `${indent}  - P95: ${data.metrics.http_req_duration.values['p(95)'].toFixed(2)}ms\n\n`;

  summary += `${indent}Success Rate: ${(100 - data.metrics.errors.values.rate * 100).toFixed(2)}%\n`;
  summary += `${indent}Failed Requests: ${data.metrics.http_req_failed.values.passes || 0}\n`;

  return summary;
}
