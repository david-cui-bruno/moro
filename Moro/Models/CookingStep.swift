import Foundation

struct CookingStep: Identifiable, Equatable {
    let id: Int
    let title: String
    let instruction: String
    let symbol: String
    let duration: Int
    static let tomatoEggs = [
        CookingStep(id: 0, title: "Start the rice", instruction: "Rinse 1 cup rice. Add water to your cooker’s 1-cup line and start.", symbol: "takeoutbag.and.cup.and.straw", duration: 0),
        CookingStep(id: 1, title: "Cut the tomatoes", instruction: "Cut 2 tomatoes into small wedges.", symbol: "carrot", duration: 0),
        CookingStep(id: 2, title: "Beat the eggs", instruction: "Beat 3 eggs with a pinch of salt.", symbol: "oval.portrait", duration: 0),
        CookingStep(id: 3, title: "Softly scramble", instruction: "Warm 1 tbsp oil over medium heat. Fold the eggs, then lift onto a plate.", symbol: "frying.pan", duration: 60),
        CookingStep(id: 4, title: "Let tomatoes soften", instruction: "Add oil and tomatoes. Stir in Mom’s squeeze of ketchup and a splash of water.", symbol: "frying.pan.fill", duration: 180),
        CookingStep(id: 5, title: "Bring them together", instruction: "Return the eggs. Gently fold until coated and heated through.", symbol: "frying.pan", duration: 60),
        CookingStep(id: 6, title: "Spoon over rice", instruction: "Serve over cooked rice. Finish with sliced scallion.", symbol: "fork.knife", duration: 0)
    ]
}
