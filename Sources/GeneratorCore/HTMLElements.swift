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

public func img(src: String, alt: String) -> HTML {
    voidElement("img", attributes: ["src": src, "alt": alt])
}

public func video(src: String) -> HTML {
    element("video", .identity, attributes: ["src": src, "controls": "controls"])
}

public func htmlDocument(title: String, body: HTML) -> HTML {
    .raw("""
    <!doctype html>
    <html lang="en">
    <head>
    <meta charset="utf-8" />
    <title>\(escapeText(title))</title>
    </head>
    <body>
    \(body.markup)
    </body>
    </html>
    """)
}
