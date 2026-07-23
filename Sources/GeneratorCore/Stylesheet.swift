public let siteStylesheet = """
:root {
  color-scheme: light dark;
  --bg: #ffffff;
  --fg: #1a1a1a;
  --muted: #6b7280;
  --code-bg: #f4f4f5;
  --code-border: #e4e4e7;
}

@media (prefers-color-scheme: dark) {
  :root {
    --bg: #14161a;
    --fg: #e4e4e7;
    --muted: #9ca3af;
    --code-bg: #1e2126;
    --code-border: #2c2f36;
  }
}

* {
  box-sizing: border-box;
}

body {
  margin: 0;
  background: var(--bg);
  color: var(--fg);
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
  line-height: 1.6;
}

main.article {
  max-width: 42rem;
  margin: 0 auto;
  padding: 3rem 1.25rem;
}

h1, h2, h3 {
  line-height: 1.25;
}

p {
  margin: 0 0 1.25em;
}

img, video {
  max-width: 100%;
  height: auto;
  border-radius: 0.5rem;
}

figure {
  margin: 2rem 0;
}

figcaption {
  margin-top: 0.5rem;
  color: var(--muted);
  font-size: 0.875rem;
  text-align: center;
}

code {
  font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, "Liberation Mono", monospace;
  font-size: 0.875em;
}

p code {
  background: var(--code-bg);
  border: 1px solid var(--code-border);
  border-radius: 0.25rem;
  padding: 0.1em 0.35em;
}

/*
 * Code blocks mimic the "Luba" Xcode theme verbatim (colors pulled directly from
 * ~/Library/Developer/Xcode/UserData/FontAndColorThemes/Luba.xccolortheme) rather than
 * following the page's own light/dark toggle — it's a dark editor theme, so the block
 * stays a fixed dark "editor" island regardless of page mode.
 */
pre {
  background: #1e2028;
  border: 1px solid #2c2f36;
  border-radius: 0.5rem;
  padding: 1rem;
  overflow-x: auto;
  margin: 0 0 1.25em;
  color: #ffffff;
}

.token-keyword { color: #ffe400; }
.token-string, .token-regex { color: #ff2700; }
.token-number { color: #ff00e3; }
.token-comment { color: #16ff00; font-style: italic; }
.token-comment-doc { color: #17bf06; font-style: italic; }
.token-mark { color: #92a1b1; font-style: italic; font-weight: 600; }
.token-attribute { color: #22fef0; }
.token-declaration-type { color: #5dd8ff; font-weight: 600; }
.token-declaration-other { color: #41a1c0; }
.token-type { color: #3ea58f; }
.token-variable { color: #65dcf3; }
.token-function-call { color: #3f90cf; }
.token-constant { color: #00ffc1; }
.token-macro { color: #e58800; }
.token-preprocessor { color: #ff8f04; }

footer {
  margin-top: 3rem;
  padding-top: 1rem;
  border-top: 1px solid var(--code-border);
  color: var(--muted);
  font-size: 0.875rem;
}
"""
