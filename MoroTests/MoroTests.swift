import Testing
import SwiftData
import UIKit
@testable import Moro

@MainActor
struct MoroTests {
    @Test func cookingNavigationResetsTimer() {
        let session = CookingSession()
        session.toggle(duration: 60)
        #expect(session.running)
        #expect(session.remaining == 60)
        session.move(1)
        #expect(session.index == 1)
        #expect(!session.running)
        #expect(session.remaining == 0)
    }
    @Test func importedStepsPreserveOriginalLanguage() {
        let recipe = Recipe(title: "番茄炒蛋", method: "打散鸡蛋\n\n切番茄\n加入鸡蛋")
        #expect(recipe.steps.count == 3)
        #expect(recipe.steps[1].instruction == "切番茄")
    }
    @Test func draftAndOriginalSurviveStorage() throws {
        let container = try ModelContainer(for: Recipe.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let recipe = Recipe(title: "Family draft", originalText: "½ tsp 盐", isDraft: true)
        context.insert(recipe)
        try context.save()
        let result = try context.fetch(FetchDescriptor<Recipe>())
        #expect(result.first?.originalText == "½ tsp 盐")
        #expect(result.first?.isDraft == true)
    }
    @Test func recognizesPrintedRecipeFixture() async throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 1000, height: 500))
        let image = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 1000, height: 500))
            ("Tomato eggs\n3 eggs\n2 tomatoes" as NSString).draw(at: CGPoint(x: 60, y: 60), withAttributes: [.font: UIFont.systemFont(ofSize: 60), .foregroundColor: UIColor.black])
        }
        let data = try #require(image.pngData())
        let text = try await TextRecognizer().recognize(images: [data])
        #expect(text.localizedStandardContains("tomato"))
        #expect(text.localizedStandardContains("eggs"))
    }
}
