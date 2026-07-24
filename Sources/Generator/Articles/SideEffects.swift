import GeneratorCore

let sideEffectsArticle = Article(
    title: "Side Effects: The Hidden Output Problem",
    slug: "side-effects",
    emphasis: .text,
    draft: true,
    number: 2,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .purity, .effects, .swift],
    blocks: [
        .heading(level: .section, text: "A cart and its total"),
        .paragraph("""
        A shopping cart, in the shape most apps give it — a class, because it's the one shared \
        model object the whole checkout flow talks to:
        """),
        .code(language: .swift, source: """
        final class Cart {
            var items: [Double]
            var discountRate: Double = 0
            init(items: [Double]) { self.items = items }
        }

        func total(of cart: Cart) -> Double {
            cart.items.reduce(0, +) * (1 - cart.discountRate)
        }

        let cart = Cart(items: [60, 40])
        total(of: cart)   // 100.0
        """),
        .heading(level: .section, text: "The subtle mutation"),
        .paragraph("""
        Marketing wants a promo banner: "With SUMMER20, you'd pay $80!" — shown before the \
        customer applies anything. Someone writes the obvious helper. To compute the would-be \
        total, it stages the rate on the cart and reuses `total(of:)`, which already knows the \
        math:
        """),
        .code(language: .swift, source: """
        func previewTotal(applying rate: Double, to cart: Cart) -> Double {
            cart.discountRate = rate
            return total(of: cart)
        }

        previewTotal(applying: 0.2, to: cart)   // 80.0 — exactly right, banner ships
        """),
        .paragraph("""
        Read that function the way a reviewer would. Its name says preview. Its return type says \
        `Double`, and the `Double` is correct. The assignment on its first line looks like \
        staging a computation — set up the input, run the math, hand back the number. And look \
        at the call site: no `&`, no `inout`, no `var` anywhere. `cart` is even declared with \
        `let`. Nothing on the page admits that anything can change.
        """),
        .heading(level: .section, text: "Boom"),
        .code(language: .swift, source: """
        total(of: cart)                         // 100.0
        previewTotal(applying: 0.2, to: cart)   // 80.0 — "just a preview"
        total(of: cart)                         // 80.0 — checkout charges this
        """),
        .paragraph("""
        The preview never got undone. Every customer whose screen merely rendered that banner \
        now checks out with 20% off — whether they used the code or not. And notice who reports \
        this bug: nobody. Customers who pay less don't complain, support hears nothing, every \
        test that builds a fresh cart passes. The company just quietly earns 20% less on every \
        order where a banner happened to appear, until someone in finance asks why revenue \
        dipped, weeks later, with nothing in the crash logs — because nothing crashed.
        """),
        .paragraph("""
        Notice what broke, formally: `total(of: cart)` appears twice with the same argument and \
        produces two different values, because a function that ran in between — one whose name \
        and signature promised a harmless read — left the world edited behind it.
        """),
        .heading(level: .section, text: "What \"side effect\" means here"),
        .paragraph("""
        `previewTotal` reaches into an object that outlives the call and mutates it. That \
        mutation is invisible in its type: `(Double, Cart) -> Double` promises a number and \
        delivers the right one, while the real damage travels through a channel no signature \
        mentions. That's a side effect: a hidden, mutated output riding along with the visible \
        one. The function doesn't lie about what it returns — it lies about what it did.
        """),
        .paragraph("""
        Swift deserves a special mention for how well it hid this. Had `Cart` been a struct, \
        that assignment wouldn't compile — the function would need `inout Cart`, the call site \
        would need `&cart`, and the `let` would refuse outright: three separate declarations of \
        "this can change", enforced by the compiler. A class binding pins only the reference, \
        not the object, so `let cart` reads as a promise of immutability and keeps none of it. \
        Reference semantics are how a mutation crosses the codebase without leaving a mark at \
        a single call site.
        """),
        .paragraph("""
        There's a second victim in the story: `total(of:)` itself. It silently depends on \
        `discountRate` — state someone else can edit at any time — which is a hidden input, the \
        mirror image of this article's hidden output. That side of the wire gets its own \
        article, next.
        """),
        .heading(level: .section, text: "The pure fix: preview by calculating, not rehearsing"),
        .paragraph("""
        A preview is a calculation, not a rehearsal. The fix is to make the math a pure function \
        of its actual inputs — items and a rate — so asking "what would the total be?" doesn't \
        require touching the cart at all:
        """),
        .code(language: .swift, source: """
        func total(of items: [Double], discountRate: Double) -> Double {
            items.reduce(0, +) * (1 - discountRate)
        }

        total(of: cart.items, discountRate: cart.discountRate)   // 100.0
        total(of: cart.items, discountRate: 0.2)                 // 80.0 — the preview
        total(of: cart.items, discountRate: cart.discountRate)   // 100.0 — cart untouched
        """),
        .paragraph("""
        The banner gets its number, the cart keeps its state, and applying a discount for real \
        becomes what it always should have been: a deliberate, visible write when the customer \
        actually redeems the code — not a leftover from rendering a banner. If you want the \
        compiler on your side too, make `Cart` a struct: every remaining mutation then has to \
        announce itself with `var`, `inout`, and `&` at each call site.
        """),
        .paragraph("""
        The principle is the same as ever: information that used to travel through a hidden \
        channel — a shared object edited on the sly — now travels through visible ones, \
        arguments in and a return value out. A function that computes an answer shouldn't \
        change the world to find it.
        """),
    ]
)
