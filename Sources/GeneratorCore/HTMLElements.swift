public func p(_ children: HTML) -> HTML {
    element("p", children)
}

public func pre(_ children: HTML) -> HTML {
    element("pre", children)
}

public func figure(_ children: HTML) -> HTML {
    element("figure", children)
}

public func figcaption(_ children: HTML) -> HTML {
    element("figcaption", children)
}

public func footer(_ children: HTML) -> HTML {
    element("footer", children)
}

public func code(_ children: HTML, language: String? = nil) -> HTML {
    element("code", children, attributes: language.map { ["class": "language-\($0)"] } ?? [:])
}

public func span(_ className: String, _ children: HTML) -> HTML {
    element("span", children, attributes: ["class": className])
}

public func img(src: String, alt: String) -> HTML {
    voidElement("img", attributes: ["src": src, "alt": alt])
}

public func video(src: String) -> HTML {
    element("video", .identity, attributes: ["src": src, "controls": "controls"])
}

public func h1(_ children: HTML) -> HTML {
    element("h1", children)
}

public func ul(_ children: HTML) -> HTML {
    element("ul", children)
}

public func li(_ children: HTML) -> HTML {
    element("li", children)
}

public func a(href: String, _ children: HTML) -> HTML {
    element("a", children, attributes: ["href": href])
}

public func htmlDocument(title: String, rootPath: String, body: HTML) -> HTML {
    .raw("""
    <!doctype html>
    <html lang="en">
    <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>\(escapeText(title))</title>
    <link rel="stylesheet" href="\(rootPath)/style.css" />
    </head>
    <body>
    \(header(homeHref: "\(rootPath)/index.html").markup)
    <main class="article">
    \(body.markup)
    </main>
    </body>
    </html>
    """)
}

func header(homeHref: String) -> HTML {
    element("header", element("nav", a(href: homeHref, .text("ios.lu"))))
}
