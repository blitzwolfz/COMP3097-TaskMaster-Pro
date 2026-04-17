//
//  LaunchScreenView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Branded splash screen displayed for a brief moment on cold start.
//

import SwiftUI

struct LaunchScreenView: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            (colorScheme == .dark ? Color.black : Color.white)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // App Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.blue)
                        .frame(width: 100, height: 100)

                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                }

                Text("TaskMaster Pro")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(colorScheme == .dark ? .white : .black)

                Text("An Advanced ToDo Application")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }
        }
    }
}
