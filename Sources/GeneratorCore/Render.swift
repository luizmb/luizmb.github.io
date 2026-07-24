import CoreFP
import CoreFPOperators
import DataStructure
import DataStructureOperators
import Foundation

func renderBlock(_ block: ContentBlock, links: [String: LinkTarget]) -> HTML {
    switch block {
    case .heading(let level, let text):
        heading(level, parseInline(text, links: links))
    case .paragraph(let text):
        p(parseInline(text, links: links))
    case .image(let url, let altText):
        img(src: url, alt: altText)
    case .video(let url, let caption):
        renderVideo(url: url, caption: caption)
    case .code(let language, let source):
        pre(code(highlightedCode(language: language, source: source), language: languageSlug(language)))
    case .equation(let content):
        displayEquation(content)
    }
}

func heading(_ level: HeadingLevel, _ children: HTML) -> HTML {
    switch level {
    case .section: h2(children)
    case .subsection: h3(children)
    }
}

func highlightedCode(language: CodeLanguage, source: String) -> HTML {
    switch language {
    case .swift: highlightSwift(source)
    }
}

func renderVideo(url: String, caption: String?) -> HTML {
    figure(mconcat([
        video(src: url),
        caption.map { figcaption(.text($0)) } ?? .identity,
    ]))
}

func languageSlug(_ language: CodeLanguage) -> String {
    switch language {
    case .swift: "swift"
    }
}

func renderFooter(generatedOn date: Date) -> HTML {
    footer(p(.text("Generated on \(date)")))
}

func articleMeta(_ article: Article) -> HTML {
    element(
        "div",
        .text(
            "Article #\(article.number)"
                + (article.published.map { " · \($0.iso)" } ?? "")
                + " · by \(article.author)"
        ),
        attributes: ["class": "article-meta"]
    )
}

func articleTags(_ tags: [Tag]) -> HTML {
    tags.isEmpty
        ? .identity
        : element(
            "div",
            mconcat(tags.map { span("tag", .text("#\($0.rawValue)")) }),
            attributes: ["class": "article-tags"]
        )
}

func articleHeader(_ article: Article) -> HTML {
    mconcat([
        h1(.text(article.title)),
        articleMeta(article),
        articleTags(article.tags),
    ])
}

public func renderArticle(_ article: Article, links: [String: LinkTarget] = [:]) -> Reader<World, HTML> {
    Reader<World, Date>.asks { $0.currentDate() } <&> { (date: Date) in
        htmlDocument(
            title: article.title,
            body: articleHeader(article)
                <> mconcat(article.blocks.map { renderBlock($0, links: links) })
                <> renderFooter(generatedOn: date)
        )
    }
}

public func writeArticle(
    _ article: Article,
    into directory: String,
    links: [String: LinkTarget] = [:]
) -> Reader<World, Result<Void, GeneratorError>> {
    (renderArticle(article, links: links) <&> { (html: HTML) in html.rendered }) >>- { (markup: String) in
        Reader<World, Result<Void, GeneratorError>>.asks { world -> Result<Void, GeneratorError> in
            world.createDirectory(directory) >>- { world.writeFile("\(directory)/\(article.slug).html", markup) }
        }
    }
}

/// Creates the output root. Must run before any write that targets a bare path in it —
/// discovered the hard way when a fully deleted `dist/` made the stylesheet write fail
/// while later steps (whose own subdirectory creation resurrects the root) succeeded.
public func prepareSite(at directory: String) -> Reader<World, Result<Void, GeneratorError>> {
    Reader<World, Result<Void, GeneratorError>>.asks { world in world.createDirectory(directory) }
}

public func writeStylesheet(to path: String) -> Reader<World, Result<Void, GeneratorError>> {
    Reader<World, Result<Void, GeneratorError>>.asks { world in world.writeFile(path, siteStylesheet) }
}

func articleListItem(_ article: Article) -> HTML {
    li(a(
        href: "/articles/\(article.slug).html",
        .text("#\(article.number) - \(article.title) (by \(article.author))")
    ))
}

public func renderHomePage(_ articles: [Article]) -> HTML {
    htmlDocument(
        title: "ios.lu — Functional Programming",
        body: mconcat([
            h1(.text("Functional Programming")),
            ul(mconcat(articles.map(articleListItem))),
        ])
    )
}

public func writeHomePage(_ articles: [Article], to path: String) -> Reader<World, Result<Void, GeneratorError>> {
    Reader<World, Result<Void, GeneratorError>>.asks { world in world.writeFile(path, renderHomePage(articles).rendered) }
}
