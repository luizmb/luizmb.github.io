import GeneratorCore

let includeDrafts = !CommandLine.arguments.contains("--publish")
let allArticles = [curryingArticle, algebraOfCurryingArticle, constArticle]
let articles = publishableArticles(allArticles, includeDrafts: includeDrafts)

func report(_ path: String, _ result: Result<Void, GeneratorError>) {
    switch result {
    case .success:
        print("Wrote \(path)")
    case .failure(let error):
        print("Failed to write \(path): \(error)")
    }
}

report("dist/style.css", writeStylesheet(to: "dist/style.css").runReader(.live))
report("dist/fonts", writeFonts(into: "dist/fonts").runReader(.live))
report("dist/index.html", writeHomePage(articles, to: "dist/index.html").runReader(.live))

for article in articles {
    report("dist/articles/\(article.slug).html", writeArticle(article, into: "dist/articles").runReader(.live))
}
