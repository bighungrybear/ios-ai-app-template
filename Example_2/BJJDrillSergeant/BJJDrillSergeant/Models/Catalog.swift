//
//  Catalog.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The app's fixed content: 18 exercises in six workouts, two per level.

import Foundation

nonisolated enum Catalog {
    
    static let workouts: [Workout] = [
        makeWorkout(
            "mat-basics", "Mat Basics", .beginner,
            summary: "The movements every escape is built on.",
            exerciseIDs: [1, 2, 3]
        ),
        makeWorkout(
            "rolling-basics", "Rolling Basics", .beginner,
            summary: "Learn to roll safely and move on all fours.",
            exerciseIDs: [4, 5, 6]
        ),
        makeWorkout(
            "scramble-flow", "Scramble Flow", .intermediate,
            summary: "Turn, sit through and come out on top.",
            exerciseIDs: [7, 8, 9]
        ),
        makeWorkout(
            "pass-and-defend", "Pass and Defend", .intermediate,
            summary: "Guard passing speed, takedown defense and strength.",
            exerciseIDs: [10, 11, 12]
        ),
        makeWorkout(
            "inversion-and-grip", "Inversion and Grip", .advanced,
            summary: "Upside-down movement and a grip that lasts.",
            exerciseIDs: [13, 14, 15]
        ),
        makeWorkout(
            "fight-pace", "Fight Pace", .advanced,
            summary: "Power and stamina for hard rounds.",
            exerciseIDs: [16, 17, 18]
        )
    ]
    
    /// One workout per level, shown on Home.
    static let recommended: [Workout] = ["mat-basics", "scramble-flow", "fight-pace"].compactMap { workout(id: $0) }
    
    static let exercises: [Exercise] = [
        Exercise(
            id: 1, name: "Shrimping (Hip Escape)", amount: "10 reps per side", minutes: 5, intensity: 5,
            summary: "From your back, push off your feet and slide your hips away to make space.",
            videoID: "uDO5hRQRqF4", channel: "TMAANZ", shape: .wide, sideBar: 0
        ),
        Exercise(
            id: 2, name: "Bridge (Upa)", amount: "10 reps per side", minutes: 5, intensity: 5,
            summary: "Plant your heels and drive your hips up and over one shoulder.",
            videoID: "d7ZQzwka_6I", channel: "COACH ZAKE", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 3, name: "Technical Stand-Up", amount: "8 reps per side", minutes: 5, intensity: 5,
            summary: "Post one hand, guard your face with the other, and stand up without giving up your base.",
            videoID: "ln9qevg_qXE", channel: "Ares East Mesa BJJ", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 4, name: "Forward Shoulder Roll", amount: "5 reps per side", minutes: 4, intensity: 5,
            summary: "Tuck your chin and roll from one shoulder to the opposite hip, keeping your head off the mat.",
            videoID: "2bxPVkBnYMI", channel: "Michael Foley's Academy of Martial Arts", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 5, name: "Backward Shoulder Roll", amount: "3–5 reps per side", minutes: 4, intensity: 5,
            summary: "Turn your head to one side and roll back over your shoulder, never over your neck.",
            videoID: "jjs0taVQstM", channel: "Dustin Brown", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 6, name: "Bear Crawl", amount: "30–45 seconds", minutes: 4, intensity: 8,
            summary: "Crawl with your knees just off the floor, moving opposite hand and foot together.",
            videoID: "-9L3rTrYo4Q", channel: "Crossrope Jump Ropes", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 7, name: "Granby Roll", amount: "8–10 reps per side", minutes: 5, intensity: 5,
            summary: "From your knees, roll across your shoulders and come back to your knees.",
            videoID: "SG_BObqKG0o", channel: "JiuJitsu FLO", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 8, name: "Sit-Through", amount: "10–12 reps, alternating", minutes: 5, intensity: 5,
            summary: "From all fours, kick one leg through to the opposite side and sit to your hip.",
            videoID: "VdaJ-ypPXm8", channel: "Gracie Barra Leeds", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 9, name: "Hip Heist", amount: "8–10 reps per side", minutes: 5, intensity: 5,
            summary: "Post a hand, lift your hips and switch them over to face the mat.",
            videoID: "o0botDe4pUc", channel: "JiuJitsu FLO", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 10, name: "Leg Drag Drill", amount: "45–60 seconds", minutes: 6, intensity: 5,
            summary: "Pull the legs across your body and step in tight. Train it with a partner, or walk through the steps alone.",
            videoID: "OP7F_c-a6VA", channel: "Gracie Barra Jiu-jitsu", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 11, name: "Sprawl", amount: "10–15 reps", minutes: 5, intensity: 8,
            summary: "Shoot your legs back and drop your hips to stop a takedown, then return to your stance.",
            videoID: "Jvo7eMR09yw", channel: "Jiu Jitsu Five-O", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 12, name: "Turkish Get-Up", amount: "3–5 reps per side", minutes: 8, intensity: 8,
            summary: "Stand up from your back and lie down again with a kettlebell locked out overhead.",
            videoID: "ktdD5SEhDfc", channel: "Sven Koch", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 13, name: "Inverted Shoulder Walk", amount: "30–45 seconds", minutes: 4, intensity: 5,
            summary: "From your back with your hips high, walk backward on your shoulders, keeping weight off your neck.",
            videoID: "89e_eQAgBIs", channel: "Coach Matt Lindland", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 14, name: "Berimbolo Drill", amount: "8–12 reps per side", minutes: 6, intensity: 5,
            summary: "Roll onto your shoulders and spin your hips under toward the back. Train it with a partner, or practice the spin alone.",
            videoID: "Y6463Y4-S_A", channel: "BJJ Fanatics", shape: .wide, sideBar: 60
        ),
        Exercise(
            id: 15, name: "Towel Pull-Up", amount: "6–10 reps", minutes: 6, intensity: 8,
            summary: "Hang a towel or gi over a bar, grip the cloth and pull your chest toward your hands.",
            videoID: "rGpRoe7mzTo", channel: "NBS Fitness", shape: .tall, sideBar: 0
        ),
        Exercise(
            id: 16, name: "Kettlebell Swing", amount: "15–20 reps", minutes: 6, intensity: 8,
            summary: "Hinge at your hips and snap them forward to swing the kettlebell to chest height.",
            videoID: "bDCeXbMJVNs", channel: "Zack Henderson", shape: .wide, sideBar: 0
        ),
        Exercise(
            id: 17, name: "Burpee Sprawl", amount: "10–15 reps", minutes: 6, intensity: 10,
            summary: "Put your hands down, jump your legs back into a sprawl, then spring back to your feet.",
            videoID: "iJEL4wf_O3U", channel: "Dimitri Giankoulas", shape: .wide, sideBar: 0
        ),
        Exercise(
            id: 18, name: "Shadow Wrestling", amount: "1–3 minutes", minutes: 8, intensity: 10,
            summary: "Move in a low stance without stopping, mixing level changes, fakes, shots and sprawls.",
            videoID: "AdU9T_YldUA", channel: "Cary Kolat", shape: .wide, sideBar: 6
        )
    ]
    
    static func workouts(for level: Level) -> [Workout] {
        workouts.filter { $0.level == level }
    }
    
    static func exercise(id: Int) -> Exercise? {
        exercises.first { $0.id == id }
    }
    
    static func workout(id: String) -> Workout? {
        workouts.first { $0.id == id }
    }
    
    private static func makeWorkout(
        _ id: String, _ name: String, _ level: Level, summary: String, exerciseIDs: [Int]
    ) -> Workout {
        // The id is also the name of the cover image
        Workout(
            id: id, name: name, summary: summary, imageName: id, level: level,
            exercises: exerciseIDs.compactMap { exercise(id: $0) }
        )
    }
}
