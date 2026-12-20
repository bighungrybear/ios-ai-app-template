//
//  SearchRules.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// The rules of Search, apart from the screen so that they can be tested.
nonisolated enum SearchRules {
    
    /// Everything in the filter that contains every word of the query.
    ///
    /// Words are the parts of the query between white space. They are compared without case and
    /// accents and may be found anywhere inside a word of the name and summary together (a routine
    /// has only its name). Results whose name contains every word come first, then the others. In each
    /// group the order is workouts, routines (as given: newest first), exercises.
    static func results(for query: String, filter: ItemFilter, routines: [Routine]) -> [ListedItem] {
        let words = fold(query).split(whereSeparator: \.isWhitespace).map(String.init)
        var nameMatches: [ListedItem] = []
        var otherMatches: [ListedItem] = []
        
        func consider(_ item: ListedItem, name: String, summary: String?) {
            let name = fold(name)
            let text = summary.map { name + " " + fold($0) } ?? name
            guard words.allSatisfy(text.contains) else { return }
            if words.allSatisfy(name.contains) {
                nameMatches.append(item)
            } else {
                otherMatches.append(item)
            }
        }
        
        if filter != .exercises {
            for workout in Catalog.workouts {
                consider(.workout(.builtIn(workout)), name: workout.name, summary: workout.summary)
            }
            for routine in routines {
                consider(.workout(.routine(routine)), name: routine.name, summary: nil)
            }
        }
        if filter != .workouts {
            for exercise in Catalog.exercises {
                consider(.exercise(exercise), name: exercise.name, summary: exercise.summary)
            }
        }
        return nameMatches + otherMatches
    }
    
    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}
