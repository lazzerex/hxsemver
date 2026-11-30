export type ReleaseType =
  | 'major'
  | 'minor'
  | 'patch'
  | 'premajor'
  | 'preminor'
  | 'prepatch'
  | 'prerelease';

export interface ParsedVersion {
  version: string;
  major: string;
  minor: string;
  patch: string;
  prerelease: string[];
  build: string[];
}

export function parse(version: string, loose?: boolean): ParsedVersion | null;
export function valid(version: string, loose?: boolean): string | null;
export function compare(a: string, b: string, loose?: boolean): -1 | 0 | 1;
export function rcompare(a: string, b: string, loose?: boolean): -1 | 0 | 1;
export function eq(a: string, b: string, loose?: boolean): boolean;
export function neq(a: string, b: string, loose?: boolean): boolean;
export function lt(a: string, b: string, loose?: boolean): boolean;
export function lte(a: string, b: string, loose?: boolean): boolean;
export function gt(a: string, b: string, loose?: boolean): boolean;
export function gte(a: string, b: string, loose?: boolean): boolean;
export function satisfies(
  version: string,
  range: string,
  loose?: boolean,
  includePrerelease?: boolean
): boolean;
export function validRange(range: string, loose?: boolean): string | null;
export function inc(
  version: string,
  release: ReleaseType,
  identifier?: string,
  loose?: boolean
): string | null;
export function maxSatisfying(
  versions: string[],
  range: string,
  loose?: boolean,
  includePrerelease?: boolean
): string | null;
export function minSatisfying(
  versions: string[],
  range: string,
  loose?: boolean,
  includePrerelease?: boolean
): string | null;
export function sort(versions: string[], loose?: boolean): string[];
export function rsort(versions: string[], loose?: boolean): string[];
export function diff(a: string, b: string, loose?: boolean): ReleaseType | null;
export function coerce(input: string, rtl?: boolean): string | null;
export function intersects(
  r1: string,
  r2: string,
  loose?: boolean,
  includePrerelease?: boolean
): boolean;
