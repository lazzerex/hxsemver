# Accessibility Statement

## Commitment

`hxsemver` is committed to making its documentation, error diagnostics, developer tooling, and community workflows accessible to people using assistive technologies, keyboard-only navigation, screen readers, and text-only terminals.

## Supported Environments

`hxsemver` is a pure software library with no graphical user interface. Accessibility applies to its documentation, type definitions, test runner output, and diagnostic messages across:

- Plain-text and Markdown documentation (`README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`) rendered on GitHub, terminal pagers, and screen readers.
- Typed API signatures and documentation in Haxe, TypeScript (`npm/index.d.ts`), and Python (`pypi/hxsemver/__init__.py` with `py.typed`).
- Structured, text-only error reporting (`SemverError` variants in Haxe and plain error messages in JavaScript/Python) that does not rely on color alone to convey meaning.
- Standard CLI test output (`utest`) compatible with screen readers and monochrome terminals.

## Known Limitations

- The header logo in `README.md` is hosted externally as an image; while it includes `alt` text and is followed by plain-text summary prose, network restrictions or offline viewing may prevent the image from loading.
- Status badges in `README.md` are SVG images with `alt` attributes; equivalent text information (version, license, target list, Haxe version) is repeated in plain Markdown tables and sections below.
- GitHub's own web interface accessibility is governed by GitHub's platform controls.

## Reporting Accessibility Barriers

If you encounter any barrier in our documentation, error messages, issue templates, or developer workflows:

1. Open an issue at https://github.com/lazzerex/hxsemver/issues using the Bug Report or Feature Request template, or mention "accessibility" in the title.
2. Describe what you were trying to do, the assistive technology or environment used (if comfortable sharing), and what blocked you.

We treat accessibility barriers as defects and welcome fixes via pull requests.
