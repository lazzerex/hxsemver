## Summary

Describe what this pull request changes and why.

## Type of change

- [ ] Bug fix (non-breaking)
- [ ] New feature (non-breaking)
- [ ] Breaking change
- [ ] Build, CI, tooling, or documentation only

## Verification

List the exact commands you ran and their results:

- [ ] `npx haxe build/test-eval.hxml`
- [ ] `npx haxe build/test-js.hxml`
- [ ] `npx haxe build/test-python.hxml`
- [ ] `npx haxe build/test-neko.hxml`
- [ ] Wrapper smoke checks (`npm` / `pypi`), if public API changed

## Checklist

- [ ] Code under `src/hxsemver/` compiles with `--macro nullSafety("hxsemver", Strict)`
- [ ] Added or updated tests covering the change (and regression test for bug fixes)
- [ ] Kept Haxe, npm (`index.cjs`, `index.mjs`, `index.d.ts`), and PyPI wrappers in sync
- [ ] Updated `README.md` or `CHANGELOG.md` if public behavior changed
