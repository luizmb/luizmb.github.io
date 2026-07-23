public let siteStylesheet = """
:root {
  color-scheme: light dark;
  --bg: #ffffff;
  --fg: #1a1a1a;
  --muted: #6b7280;
  --code-bg: #f4f4f5;
  --code-border: #e4e4e7;

  --token-keyword: #a626a4;
  --token-string: #50a14f;
  --token-number: #986801;
  --token-comment: #a0a1a7;
}

@media (prefers-color-scheme: dark) {
  :root {
    --bg: #14161a;
    --fg: #e4e4e7;
    --muted: #9ca3af;
    --code-bg: #1e2126;
    --code-border: #2c2f36;

    --token-keyword: #c678dd;
    --token-string: #98c379;
    --token-number: #d19a66;
    --token-comment: #7f848e;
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

pre {
  background: var(--code-bg);
  border: 1px solid var(--code-border);
  border-radius: 0.5rem;
  padding: 1rem;
  overflow-x: auto;
  margin: 0 0 1.25em;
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

.token-keyword { color: var(--token-keyword); font-weight: 600; }
.token-string { color: var(--token-string); }
.token-number { color: var(--token-number); }
.token-comment { color: var(--token-comment); font-style: italic; }

footer {
  margin-top: 3rem;
  padding-top: 1rem;
  border-top: 1px solid var(--code-border);
  color: var(--muted);
  font-size: 0.875rem;
}
"""
