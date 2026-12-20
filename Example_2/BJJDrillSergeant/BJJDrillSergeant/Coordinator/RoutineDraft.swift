//
//  RoutineDraft.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Observation

/// The routine being made. Both steps of the create flow share it.
@Observable
final class RoutineDraft {
    
    /// In the order they were tapped
    var exerciseIDs: [Int] = []
    
    /// As typed. `AppDataStore` cleans it when it saves the routine.
    var name = ""
    
    /// Whether step 1 is complete
    var canGoOn: Bool { !exerciseIDs.isEmpty }
    
    var canSave: Bool { canGoOn && !NameRule.cleaned(name).isEmpty }
    
    func toggle(_ exerciseID: Int) {
        if let index = exerciseIDs.firstIndex(of: exerciseID) {
            exerciseIDs.remove(at: index)
        } else {
            exerciseIDs.append(exerciseID)
        }
    }
    
    /// The exercise's place in the routine, from 1. Nil if it is not picked.
    func position(of exerciseID: Int) -> Int? {
        exerciseIDs.firstIndex(of: exerciseID).map { $0 + 1 }
    }
}
