# ios.lu

Static website and companion videocast about functional programming, built with plain HTML and PureScript.

## Stack

- [PureScript](https://www.purescript.org/) compiled via [Spago](https://github.com/purescript/spago)
- [esbuild](https://esbuild.github.io/) for bundling
- Plain HTML, no framework

## Development

```bash
npm install
npm run build    # compile PureScript
npm run bundle    # bundle to dist/app.js
npm run serve     # serve index.html locally
```

Source lives in `src/`, tests in `test/`.
