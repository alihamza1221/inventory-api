const test = require('node:test');
const assert = require('node:assert/strict');
const { remainingStock } = require('../src/stock');

test('valid: returns quantity minus sold', () => {
  assert.equal(remainingStock(10, 3), 8);
});

test('invalid: rejects sold greater than quantity', () => {
  assert.throws(() => remainingStock(5, 8), /sold cannot exceed quantity/);
});
