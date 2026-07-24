import Foundation
import GeneratorCore

let includeDrafts = !CommandLine.arguments.contains("--publish")
let allArticles = [
    pureFunctionsArticle,
    sideEffectsArticle,
    coEffectsArticle,
    referentialTransparencyArticle,
    firstClassFunctionsArticle,
    curryingArticle,
    structsAsFrozenArgumentsArticle,
    constArticle,
    countingTypesArticle,
    productTypesArticle,
    sumTypesArticle,
    neverAndVoidArticle,
    identityAbsurdIgnoreArticle,
    algebraOfCurryingArticle,
    lazyValuesArticle,
    functionCompositionArticle,
    compositionIsAssociativeArticle,
    tacitStyleArticle,
    identityFunctionArticle,
    semigroupsAndMonoidsArticle,
    mapOptionalArticle,
    mapArrayArticle,
    mapResultArticle,
    mapPublisherArticle,
    theShapeOfMapArticle,
    functorLawsArticle,
    whatMapMustNotDoArticle,
    whatIsACategoryArticle,
    initialAndTerminalObjectsArticle,
    functorsCategoricallyArticle,
    naturalTransformationsArticle,
    whySwiftCantSpellFunctorArticle,
]
let articles = publishableArticles(allArticles, includeDrafts: includeDrafts)

let brokenLinks = undefinedLinkSlugs(in: allArticles)
guard brokenLinks.isEmpty else {
    print("Broken article links — no article has these slugs: \(brokenLinks)")
    exit(1)
}

let links = linkTable(all: allArticles, published: articles)

func report(_ path: String, _ result: Result<Void, GeneratorError>) {
    switch result {
    case .success:
        print("Wrote \(path)")
    case .failure(let error):
        print("Failed to write \(path): \(error)")
    }
}

report("dist/", prepareSite(at: "dist").runReader(.live))
report("dist/style.css", writeStylesheet(to: "dist/style.css").runReader(.live))
report("dist/fonts", writeFonts(into: "dist/fonts").runReader(.live))
report("dist/index.html", writeHomePage(articles, to: "dist/index.html").runReader(.live))

for article in articles {
    report("dist/articles/\(article.slug).html", writeArticle(article, into: "dist/articles", links: links).runReader(.live))
}
