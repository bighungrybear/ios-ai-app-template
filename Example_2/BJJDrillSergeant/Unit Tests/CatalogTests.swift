//
//  CatalogTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The spec's two content tables, copied as text, compared with the catalog row by row.

import Foundation
import Testing
import UIKit
@testable import BJJDrillSergeant

struct CatalogTests {
    
    private let workoutTable = """
    | Beginner | Mat Basics | `mat-basics.png` | The movements every escape is built on. | 1, 2, 3 |
    | Beginner | Rolling Basics | `rolling-basics.png` | Learn to roll safely and move on all fours. | 4, 5, 6 |
    | Intermediate | Scramble Flow | `scramble-flow.png` | Turn, sit through and come out on top. | 7, 8, 9 |
    | Intermediate | Pass and Defend | `pass-and-defend.jpeg` | Guard passing speed, takedown defense and strength. | 10, 11, 12 |
    | Advanced | Inversion and Grip | `inversion-and-grip.jpeg` | Upside-down movement and a grip that lasts. | 13, 14, 15 |
    | Advanced | Fight Pace | `fight-pace.jpeg` | Power and stamina for hard rounds. | 16, 17, 18 |
    """
    
    private let exerciseTable = """
    | 1 | Shrimping (Hip Escape) | 10 reps per side | 5 | 5 | From your back, push off your feet and slide your hips away to make space. | `uDO5hRQRqF4` | wide | TMAANZ |
    | 2 | Bridge (Upa) | 10 reps per side | 5 | 5 | Plant your heels and drive your hips up and over one shoulder. | `d7ZQzwka_6I` | tall | COACH ZAKE |
    | 3 | Technical Stand-Up | 8 reps per side | 5 | 5 | Post one hand, guard your face with the other, and stand up without giving up your base. | `ln9qevg_qXE` | tall | Ares East Mesa BJJ |
    | 4 | Forward Shoulder Roll | 5 reps per side | 4 | 5 | Tuck your chin and roll from one shoulder to the opposite hip, keeping your head off the mat. | `2bxPVkBnYMI` | tall | Michael Foley's Academy of Martial Arts |
    | 5 | Backward Shoulder Roll | 3–5 reps per side | 4 | 5 | Turn your head to one side and roll back over your shoulder, never over your neck. | `jjs0taVQstM` | tall | Dustin Brown |
    | 6 | Bear Crawl | 30–45 seconds | 4 | 8 | Crawl with your knees just off the floor, moving opposite hand and foot together. | `-9L3rTrYo4Q` | tall | Crossrope Jump Ropes |
    | 7 | Granby Roll | 8–10 reps per side | 5 | 5 | From your knees, roll across your shoulders and come back to your knees. | `SG_BObqKG0o` | tall | JiuJitsu FLO |
    | 8 | Sit-Through | 10–12 reps, alternating | 5 | 5 | From all fours, kick one leg through to the opposite side and sit to your hip. | `VdaJ-ypPXm8` | tall | Gracie Barra Leeds |
    | 9 | Hip Heist | 8–10 reps per side | 5 | 5 | Post a hand, lift your hips and switch them over to face the mat. | `o0botDe4pUc` | tall | JiuJitsu FLO |
    | 10 | Leg Drag Drill | 45–60 seconds | 6 | 5 | Pull the legs across your body and step in tight. Train it with a partner, or walk through the steps alone. | `OP7F_c-a6VA` | tall | Gracie Barra Jiu-jitsu |
    | 11 | Sprawl | 10–15 reps | 5 | 8 | Shoot your legs back and drop your hips to stop a takedown, then return to your stance. | `Jvo7eMR09yw` | tall | Jiu Jitsu Five-O |
    | 12 | Turkish Get-Up | 3–5 reps per side | 8 | 8 | Stand up from your back and lie down again with a kettlebell locked out overhead. | `ktdD5SEhDfc` | tall | Sven Koch |
    | 13 | Inverted Shoulder Walk | 30–45 seconds | 4 | 5 | From your back with your hips high, walk backward on your shoulders, keeping weight off your neck. | `89e_eQAgBIs` | tall | Coach Matt Lindland |
    | 14 | Berimbolo Drill | 8–12 reps per side | 6 | 5 | Roll onto your shoulders and spin your hips under toward the back. Train it with a partner, or practice the spin alone. | `Y6463Y4-S_A` | wide | BJJ Fanatics |
    | 15 | Towel Pull-Up | 6–10 reps | 6 | 8 | Hang a towel or gi over a bar, grip the cloth and pull your chest toward your hands. | `rGpRoe7mzTo` | tall | NBS Fitness |
    | 16 | Kettlebell Swing | 15–20 reps | 6 | 8 | Hinge at your hips and snap them forward to swing the kettlebell to chest height. | `bDCeXbMJVNs` | wide | Zack Henderson |
    | 17 | Burpee Sprawl | 10–15 reps | 6 | 10 | Put your hands down, jump your legs back into a sprawl, then spring back to your feet. | `iJEL4wf_O3U` | wide | Dimitri Giankoulas |
    | 18 | Shadow Wrestling | 1–3 minutes | 8 | 10 | Move in a low stance without stopping, mixing level changes, fakes, shots and sprawls. | `AdU9T_YldUA` | wide | Cary Kolat |
    """
    
    /// The cells of each row
    private func rows(_ table: String) -> [[String]] {
        table.split(separator: "\n").map { line in
            line.split(separator: "|").map {
                $0.trimmingCharacters(in: CharacterSet(charactersIn: " `"))
            }
        }
    }
    
    @Test func exercisesMatchTheSpec() {
        let rows = rows(exerciseTable)
        #expect(rows.count == 18)
        let catalog = Catalog.exercises.map { exercise in
            [
                "\(exercise.id)", exercise.name, exercise.amount, "\(exercise.minutes)", "\(exercise.intensity)",
                exercise.summary, exercise.videoID, "\(exercise.shape)", exercise.channel
            ]
        }
        #expect(catalog.count == rows.count)
        for (actual, expected) in zip(catalog, rows) {
            #expect(actual == expected)
        }
    }
    
    @Test func workoutsMatchTheSpec() {
        let rows = rows(workoutTable)
        #expect(rows.count == 6)
        let catalog = Catalog.workouts.map { workout in
            [
                workout.level.title, workout.name, workout.imageName, workout.summary,
                workout.exercises.map { "\($0.id)" }.joined(separator: ", ")
            ]
        }
        #expect(catalog.count == rows.count)
        for (actual, var expected) in zip(catalog, rows) {
            expected[2] = (expected[2] as NSString).deletingPathExtension
            #expect(actual == expected)
        }
    }
    
    @Test func coverImagesAreInTheApp() {
        for workout in Catalog.workouts {
            #expect(workout.id == workout.imageName)
            #expect(UIImage(named: workout.imageName) != nil, "\(workout.imageName)")
        }
    }
    
    @Test func levelsHaveTwoWorkoutsInOrder() {
        #expect(Level.allCases.map(\.title) == ["Beginner", "Intermediate", "Advanced"])
        #expect(Catalog.workouts(for: .beginner).map(\.id) == ["mat-basics", "rolling-basics"])
        #expect(Catalog.workouts(for: .intermediate).map(\.id) == ["scramble-flow", "pass-and-defend"])
        #expect(Catalog.workouts(for: .advanced).map(\.id) == ["inversion-and-grip", "fight-pace"])
    }
    
    @Test func recommendsOneWorkoutPerLevel() {
        #expect(Catalog.recommended.map(\.id) == ["mat-basics", "scramble-flow", "fight-pace"])
    }
    
    @Test func unknownIDsFindNothing() {
        #expect(Catalog.exercise(id: 0) == nil)
        #expect(Catalog.exercise(id: 19) == nil)
        #expect(Catalog.workout(id: "unknown") == nil)
    }
    
    @Test func linksPointToTheVideoAndItsPicture() throws {
        // Its video ID starts with a minus sign
        let bearCrawl = try #require(Catalog.exercise(id: 6))
        #expect(bearCrawl.videoURL.absoluteString == "https://www.youtube.com/watch?v=-9L3rTrYo4Q")
        #expect(bearCrawl.pictureURL.absoluteString == "https://i.ytimg.com/vi/-9L3rTrYo4Q/hqdefault.jpg")
        #expect(Set(Catalog.exercises.map(\.videoURL)).count == 18)
    }
    
    @Test func tallPicturesKeepOnlyTheMiddleStrip() {
        let strip = CGRect(x: 138.75, y: 0, width: 202.5, height: 360)
        for exercise in Catalog.exercises where exercise.shape == .tall {
            #expect(strip.contains(exercise.pictureCrop), "\(exercise.name)")
            #expect(exercise.pictureCrop.width >= 200)
            #expect(exercise.pictureCrop.height == 360)
        }
    }
    
    @Test func widePicturesKeepOnlyTheMiddleAreaWithoutBars() {
        for exercise in Catalog.exercises where exercise.shape == .wide {
            let bar: CGFloat = [14: 60, 18: 6][exercise.id] ?? 0
            #expect(exercise.sideBar == bar)
            #expect(exercise.pictureCrop.minX == bar)
            #expect(exercise.pictureCrop.maxX == 480 - bar)
            #expect((46...47).contains(exercise.pictureCrop.minY))
            #expect((313...314).contains(exercise.pictureCrop.maxY))
        }
    }
}
