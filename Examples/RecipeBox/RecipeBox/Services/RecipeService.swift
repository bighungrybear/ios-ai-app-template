//
//  RecipeService.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Where recipes come from. The app has no server, so the recipes are fake and kept in memory.

import Foundation

/// Loads the recipe categories.
protocol RecipeServiceProtocol {
    /// All categories with their recipes. Throws `AppError.server` in debug builds
    /// while the `simulateLoadFailure` flag is on.
    func categories() async throws -> [RecipeCategory]
}

/// Recipes written in code, returned after a short delay to look like loading.
final class InMemoryRecipeService: RecipeServiceProtocol {
    private let delay: Duration
    private let defaults: UserDefaultsServiceProtocol
    
    /// - Parameters:
    ///   - delay: How long `categories()` waits. Tests pass `.zero`.
    ///   - defaults: Where the `simulateLoadFailure` flag is read.
    init(delay: Duration = .milliseconds(500), defaults: UserDefaultsServiceProtocol) {
        self.delay = delay
        self.defaults = defaults
    }
    
    func categories() async throws -> [RecipeCategory] {
        // Read when the load starts, so changing the flag while this load waits affects only the next load.
        #if DEBUG
        let shouldFail = defaults.bool(forKey: .simulateLoadFailure)
        #else
        let shouldFail = false // A release build never simulates a failure.
        #endif
        
        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        if shouldFail {
            throw AppError.server(statusCode: 503, message: "Simulated load failure")
        }
        return Self.sampleCategories
    }
    
    // MARK: - Sample data
    
    static let sampleCategories: [RecipeCategory] = [
        RecipeCategory(id: "breakfast", name: "Breakfast", recipes: [
            Recipe(
                id: "scrambled-eggs",
                name: "Scrambled Eggs",
                summary: "Soft, creamy eggs with just a few ingredients.",
                servings: 2,
                prepMinutes: 3,
                cookMinutes: 5,
                difficulty: .easy,
                ingredients: [
                    Ingredient(id: "scrambled-eggs-i1", name: "Eggs", quantity: "4"),
                    Ingredient(id: "scrambled-eggs-i2", name: "Butter", quantity: "1 tbsp"),
                    Ingredient(id: "scrambled-eggs-i3", name: "Milk", quantity: "2 tbsp"),
                    Ingredient(id: "scrambled-eggs-i4", name: "Salt", quantity: "1 pinch"),
                    Ingredient(id: "scrambled-eggs-i5", name: "Black pepper", quantity: "1 pinch")
                ],
                steps: [
                    RecipeStep(id: "scrambled-eggs-s1", instruction: "Crack the eggs into a bowl, add the milk, salt and pepper, and whisk until smooth.", timerSeconds: nil),
                    RecipeStep(id: "scrambled-eggs-s2", instruction: "Melt the butter in a non-stick pan over low heat.", timerSeconds: nil),
                    RecipeStep(id: "scrambled-eggs-s3", instruction: "Pour in the eggs and let them sit for 20 seconds, then stir gently with a spatula.", timerSeconds: nil),
                    RecipeStep(id: "scrambled-eggs-s4", instruction: "Keep folding the eggs slowly until they are just set but still glossy.", timerSeconds: 120),
                    RecipeStep(id: "scrambled-eggs-s5", instruction: "Take the pan off the heat and serve right away.", timerSeconds: nil)
                ]
            ),
            Recipe(
                id: "pancakes",
                name: "Pancakes",
                summary: "Fluffy pancakes for a slow morning.",
                servings: 4,
                prepMinutes: 10,
                cookMinutes: 15,
                difficulty: .medium,
                ingredients: [
                    Ingredient(id: "pancakes-i1", name: "Plain flour", quantity: "200 g"),
                    Ingredient(id: "pancakes-i2", name: "Baking powder", quantity: "2 tsp"),
                    Ingredient(id: "pancakes-i3", name: "Sugar", quantity: "2 tbsp"),
                    Ingredient(id: "pancakes-i4", name: "Milk", quantity: "250 ml"),
                    Ingredient(id: "pancakes-i5", name: "Egg", quantity: "1"),
                    Ingredient(id: "pancakes-i6", name: "Melted butter", quantity: "30 g"),
                    Ingredient(id: "pancakes-i7", name: "Salt", quantity: "1 pinch")
                ],
                steps: [
                    RecipeStep(id: "pancakes-s1", instruction: "Mix the flour, baking powder, sugar and salt in a large bowl.", timerSeconds: nil),
                    RecipeStep(id: "pancakes-s2", instruction: "Whisk the milk, egg and melted butter together in a jug.", timerSeconds: nil),
                    RecipeStep(id: "pancakes-s3", instruction: "Pour the wet mixture into the dry and stir until just combined. A few lumps are fine.", timerSeconds: nil),
                    RecipeStep(id: "pancakes-s4", instruction: "Let the batter rest.", timerSeconds: 300),
                    RecipeStep(id: "pancakes-s5", instruction: "Heat a lightly oiled pan over medium heat and pour in a ladle of batter.", timerSeconds: nil),
                    RecipeStep(id: "pancakes-s6", instruction: "Cook until bubbles appear on the surface, then flip.", timerSeconds: 120),
                    RecipeStep(id: "pancakes-s7", instruction: "Cook the other side until golden and serve warm.", timerSeconds: 60)
                ]
            ),
            Recipe(
                id: "overnight-oats",
                name: "Overnight Oats",
                summary: "Prepare tonight, eat tomorrow with no cooking.",
                servings: 1,
                prepMinutes: 5,
                cookMinutes: 0,
                difficulty: .easy,
                ingredients: [
                    Ingredient(id: "overnight-oats-i1", name: "Rolled oats", quantity: "50 g"),
                    Ingredient(id: "overnight-oats-i2", name: "Milk", quantity: "120 ml"),
                    Ingredient(id: "overnight-oats-i3", name: "Plain yogurt", quantity: "60 g"),
                    Ingredient(id: "overnight-oats-i4", name: "Honey", quantity: "1 tbsp"),
                    Ingredient(id: "overnight-oats-i5", name: "Chia seeds", quantity: "1 tsp"),
                    Ingredient(id: "overnight-oats-i6", name: "Berries", quantity: "80 g")
                ],
                steps: [
                    RecipeStep(id: "overnight-oats-s1", instruction: "Put the oats, milk, yogurt, honey and chia seeds in a jar.", timerSeconds: nil),
                    RecipeStep(id: "overnight-oats-s2", instruction: "Stir well, then close the jar.", timerSeconds: nil),
                    RecipeStep(id: "overnight-oats-s3", instruction: "Chill in the fridge for at least 6 hours.", timerSeconds: 21600),
                    RecipeStep(id: "overnight-oats-s4", instruction: "Stir again, top with the berries and eat cold.", timerSeconds: nil)
                ]
            )
        ]),
        RecipeCategory(id: "main-dishes", name: "Main Dishes", recipes: [
            Recipe(
                id: "tomato-pasta",
                name: "Tomato Pasta",
                summary: "A simple weeknight pasta with garlic and basil.",
                servings: 2,
                prepMinutes: 10,
                cookMinutes: 20,
                difficulty: .easy,
                ingredients: [
                    Ingredient(id: "tomato-pasta-i1", name: "Spaghetti", quantity: "200 g"),
                    Ingredient(id: "tomato-pasta-i2", name: "Canned tomatoes", quantity: "400 g"),
                    Ingredient(id: "tomato-pasta-i3", name: "Garlic", quantity: "2 cloves"),
                    Ingredient(id: "tomato-pasta-i4", name: "Olive oil", quantity: "2 tbsp"),
                    Ingredient(id: "tomato-pasta-i5", name: "Fresh basil", quantity: "1 handful"),
                    Ingredient(id: "tomato-pasta-i6", name: "Salt", quantity: "1 tsp"),
                    Ingredient(id: "tomato-pasta-i7", name: "Parmesan", quantity: "30 g")
                ],
                steps: [
                    RecipeStep(id: "tomato-pasta-s1", instruction: "Bring a large pot of salted water to the boil.", timerSeconds: nil),
                    RecipeStep(id: "tomato-pasta-s2", instruction: "Warm the olive oil in a pan and cook the sliced garlic for one minute.", timerSeconds: 60),
                    RecipeStep(id: "tomato-pasta-s3", instruction: "Add the tomatoes and simmer, breaking them up with a spoon.", timerSeconds: 600),
                    RecipeStep(id: "tomato-pasta-s4", instruction: "Cook the spaghetti in the boiling water until al dente.", timerSeconds: 600),
                    RecipeStep(id: "tomato-pasta-s5", instruction: "Toss the drained pasta with the sauce and torn basil.", timerSeconds: nil),
                    RecipeStep(id: "tomato-pasta-s6", instruction: "Serve with grated parmesan.", timerSeconds: nil)
                ]
            ),
            Recipe(
                id: "chicken-stir-fry",
                name: "Chicken Stir-Fry",
                summary: "Quick chicken and vegetables in a savory sauce.",
                servings: 3,
                prepMinutes: 15,
                cookMinutes: 10,
                difficulty: .medium,
                ingredients: [
                    Ingredient(id: "chicken-stir-fry-i1", name: "Chicken breast", quantity: "400 g"),
                    Ingredient(id: "chicken-stir-fry-i2", name: "Bell pepper", quantity: "1"),
                    Ingredient(id: "chicken-stir-fry-i3", name: "Broccoli florets", quantity: "150 g"),
                    Ingredient(id: "chicken-stir-fry-i4", name: "Carrot", quantity: "1"),
                    Ingredient(id: "chicken-stir-fry-i5", name: "Soy sauce", quantity: "3 tbsp"),
                    Ingredient(id: "chicken-stir-fry-i6", name: "Garlic", quantity: "2 cloves"),
                    Ingredient(id: "chicken-stir-fry-i7", name: "Ginger", quantity: "1 tbsp"),
                    Ingredient(id: "chicken-stir-fry-i8", name: "Vegetable oil", quantity: "2 tbsp")
                ],
                steps: [
                    RecipeStep(id: "chicken-stir-fry-s1", instruction: "Slice the chicken, pepper and carrot into thin strips.", timerSeconds: nil),
                    RecipeStep(id: "chicken-stir-fry-s2", instruction: "Heat the oil in a wok over high heat until it just starts to smoke.", timerSeconds: nil),
                    RecipeStep(id: "chicken-stir-fry-s3", instruction: "Stir-fry the chicken until golden and cooked through.", timerSeconds: 300),
                    RecipeStep(id: "chicken-stir-fry-s4", instruction: "Add the garlic, ginger, carrot and broccoli and keep stirring.", timerSeconds: 180),
                    RecipeStep(id: "chicken-stir-fry-s5", instruction: "Add the pepper and soy sauce and toss for one more minute.", timerSeconds: 60),
                    RecipeStep(id: "chicken-stir-fry-s6", instruction: "Serve over rice.", timerSeconds: nil)
                ]
            ),
            Recipe(
                id: "vegetable-curry",
                name: "Vegetable Curry",
                summary: "A mild, creamy curry with chickpeas.",
                servings: 4,
                prepMinutes: 15,
                cookMinutes: 30,
                difficulty: .medium,
                ingredients: [
                    Ingredient(id: "vegetable-curry-i1", name: "Onion", quantity: "1"),
                    Ingredient(id: "vegetable-curry-i2", name: "Garlic", quantity: "3 cloves"),
                    Ingredient(id: "vegetable-curry-i3", name: "Curry paste", quantity: "2 tbsp"),
                    Ingredient(id: "vegetable-curry-i4", name: "Coconut milk", quantity: "400 ml"),
                    Ingredient(id: "vegetable-curry-i5", name: "Chickpeas", quantity: "1 can"),
                    Ingredient(id: "vegetable-curry-i6", name: "Sweet potato", quantity: "300 g"),
                    Ingredient(id: "vegetable-curry-i7", name: "Spinach", quantity: "100 g"),
                    Ingredient(id: "vegetable-curry-i8", name: "Vegetable oil", quantity: "1 tbsp"),
                    Ingredient(id: "vegetable-curry-i9", name: "Salt", quantity: "1 tsp")
                ],
                steps: [
                    RecipeStep(id: "vegetable-curry-s1", instruction: "Dice the onion and sweet potato, and crush the garlic.", timerSeconds: nil),
                    RecipeStep(id: "vegetable-curry-s2", instruction: "Fry the onion in the oil until soft.", timerSeconds: 300),
                    RecipeStep(id: "vegetable-curry-s3", instruction: "Stir in the garlic and curry paste and cook until fragrant.", timerSeconds: 60),
                    RecipeStep(id: "vegetable-curry-s4", instruction: "Add the sweet potato, chickpeas and coconut milk, then bring to a gentle simmer.", timerSeconds: nil),
                    RecipeStep(id: "vegetable-curry-s5", instruction: "Simmer with the lid on until the sweet potato is tender.", timerSeconds: 1200),
                    RecipeStep(id: "vegetable-curry-s6", instruction: "Stir in the spinach until it wilts, and season with salt.", timerSeconds: 120)
                ]
            ),
            Recipe(
                id: "beef-tacos",
                name: "Beef Tacos",
                summary: "Seasoned beef in warm tortillas with fresh toppings.",
                servings: 4,
                prepMinutes: 15,
                cookMinutes: 15,
                difficulty: .easy,
                ingredients: [
                    Ingredient(id: "beef-tacos-i1", name: "Minced beef", quantity: "400 g"),
                    Ingredient(id: "beef-tacos-i2", name: "Taco seasoning", quantity: "2 tbsp"),
                    Ingredient(id: "beef-tacos-i3", name: "Tortillas", quantity: "8"),
                    Ingredient(id: "beef-tacos-i4", name: "Tomato", quantity: "2"),
                    Ingredient(id: "beef-tacos-i5", name: "Lettuce", quantity: "1 handful"),
                    Ingredient(id: "beef-tacos-i6", name: "Cheddar", quantity: "80 g"),
                    Ingredient(id: "beef-tacos-i7", name: "Sour cream", quantity: "4 tbsp"),
                    Ingredient(id: "beef-tacos-i8", name: "Onion", quantity: "1")
                ],
                steps: [
                    RecipeStep(id: "beef-tacos-s1", instruction: "Chop the tomatoes, onion and lettuce, and grate the cheese.", timerSeconds: nil),
                    RecipeStep(id: "beef-tacos-s2", instruction: "Brown the beef in a dry pan, breaking it up as it cooks.", timerSeconds: 420),
                    RecipeStep(id: "beef-tacos-s3", instruction: "Stir in the taco seasoning and a splash of water.", timerSeconds: 180),
                    RecipeStep(id: "beef-tacos-s4", instruction: "Warm the tortillas in a dry pan for 20 seconds on each side.", timerSeconds: nil),
                    RecipeStep(id: "beef-tacos-s5", instruction: "Fill the tortillas with beef and toppings and serve.", timerSeconds: nil)
                ]
            ),
            Recipe(
                id: "baked-salmon",
                name: "Baked Salmon",
                summary: "Lemon and herb salmon baked in one tray.",
                servings: 2,
                prepMinutes: 10,
                cookMinutes: 15,
                difficulty: .medium,
                ingredients: [
                    Ingredient(id: "baked-salmon-i1", name: "Salmon fillets", quantity: "2"),
                    Ingredient(id: "baked-salmon-i2", name: "Lemon", quantity: "1"),
                    Ingredient(id: "baked-salmon-i3", name: "Olive oil", quantity: "1 tbsp"),
                    Ingredient(id: "baked-salmon-i4", name: "Garlic", quantity: "1 clove"),
                    Ingredient(id: "baked-salmon-i5", name: "Fresh dill", quantity: "1 tbsp"),
                    Ingredient(id: "baked-salmon-i6", name: "Salt", quantity: "1 pinch"),
                    Ingredient(id: "baked-salmon-i7", name: "Black pepper", quantity: "1 pinch")
                ],
                steps: [
                    RecipeStep(id: "baked-salmon-s1", instruction: "Heat the oven to 200 C and line a tray with baking paper.", timerSeconds: nil),
                    RecipeStep(id: "baked-salmon-s2", instruction: "Place the salmon on the tray and rub with oil, crushed garlic, salt and pepper.", timerSeconds: nil),
                    RecipeStep(id: "baked-salmon-s3", instruction: "Top with lemon slices and dill.", timerSeconds: nil),
                    RecipeStep(id: "baked-salmon-s4", instruction: "Bake until the salmon flakes easily with a fork.", timerSeconds: 720),
                    RecipeStep(id: "baked-salmon-s5", instruction: "Rest for two minutes, then serve with the pan juices.", timerSeconds: 120)
                ]
            )
        ]),
        RecipeCategory(id: "desserts", name: "Desserts", recipes: [
            Recipe(
                id: "chocolate-mug-cake",
                name: "Chocolate Mug Cake",
                summary: "A single warm chocolate cake from the microwave.",
                servings: 1,
                prepMinutes: 5,
                cookMinutes: 2,
                difficulty: .easy,
                ingredients: [
                    Ingredient(id: "chocolate-mug-cake-i1", name: "Plain flour", quantity: "4 tbsp"),
                    Ingredient(id: "chocolate-mug-cake-i2", name: "Cocoa powder", quantity: "2 tbsp"),
                    Ingredient(id: "chocolate-mug-cake-i3", name: "Sugar", quantity: "3 tbsp"),
                    Ingredient(id: "chocolate-mug-cake-i4", name: "Baking powder", quantity: "1/4 tsp"),
                    Ingredient(id: "chocolate-mug-cake-i5", name: "Milk", quantity: "3 tbsp"),
                    Ingredient(id: "chocolate-mug-cake-i6", name: "Vegetable oil", quantity: "2 tbsp"),
                    Ingredient(id: "chocolate-mug-cake-i7", name: "Chocolate chips", quantity: "1 tbsp")
                ],
                steps: [
                    RecipeStep(id: "chocolate-mug-cake-s1", instruction: "Mix the flour, cocoa, sugar and baking powder in a large mug.", timerSeconds: nil),
                    RecipeStep(id: "chocolate-mug-cake-s2", instruction: "Stir in the milk and oil until there are no dry patches.", timerSeconds: nil),
                    RecipeStep(id: "chocolate-mug-cake-s3", instruction: "Drop in the chocolate chips.", timerSeconds: nil),
                    RecipeStep(id: "chocolate-mug-cake-s4", instruction: "Microwave on high until the cake has risen and set.", timerSeconds: 90),
                    RecipeStep(id: "chocolate-mug-cake-s5", instruction: "Let it cool for a minute before eating.", timerSeconds: 60)
                ]
            )
        ])
    ]
}
