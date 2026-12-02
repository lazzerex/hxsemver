'use strict';

const compiled = require('./dist/hxsemver.cjs');
const api = compiled.HxSemver;

module.exports = {
  parse: api.parse,
  valid: api.valid,
  compare: api.compare,
  rcompare: api.rcompare,
  eq: api.eq,
  neq: api.neq,
  lt: api.lt,
  lte: api.lte,
  gt: api.gt,
  gte: api.gte,
  satisfies: api.satisfies,
  validRange: api.validRange,
  minVersion: api.minVersion,
  gtr: api.gtr,
  ltr: api.ltr,
  outside: api.outside,
  simplifyRange: api.simplifyRange,
  inc: api.inc,
  maxSatisfying: api.maxSatisfying,
  minSatisfying: api.minSatisfying,
  sort: api.sort,
  rsort: api.rsort,
  diff: api.diff,
  coerce: api.coerce,
  intersects: api.intersects
};
