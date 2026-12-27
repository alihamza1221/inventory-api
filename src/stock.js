// Pure stock calculation, kept apart from Express so it is easy to test.
const isNonNegativeInt = (value) => Number.isSafeInteger(value) && value >= 0;

function remainingStock(quantity, sold) {
  if (!isNonNegativeInt(quantity) || !isNonNegativeInt(sold)) {
    throw new RangeError('quantity and sold must be non-negative integers');
  }
  if (sold > quantity) {
    throw new RangeError('sold cannot exceed quantity');
  }
  return quantity - sold;
}

module.exports = { remainingStock };
