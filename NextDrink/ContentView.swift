//
//  ContentView.swift
//  NextDrink
//
//  Created by Josh Jovovich on 6/22/26.
//

import SwiftUI

struct ContentView: View {
    let placeName = "Midnight Taproom"
    let category = "Bar"
    let distance = "0.4 mi away"
    let status = "Open until 1:00 AM"
    let categories = ["Bars", "Breweries", "Liquor Stores"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.08),
                    Color(red: 0.10, green: 0.06, blue: 0.14),
                    Color(red: 0.03, green: 0.03, blue: 0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 28) {
                header

                nearestLocationCard

                categorySection

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 20)
        }
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NextDrink")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Find your next stop")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.72))
        }
    }

    var nearestLocationCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Nearest location")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(red: 0.98, green: 0.72, blue: 0.32))
                        .textCase(.uppercase)

                    Text(placeName)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(
                        Color(red: 0.98, green: 0.72, blue: 0.32),
                        Color.white.opacity(0.16)
                    )
            }

            HStack(spacing: 12) {
                detailPill(text: category, systemImage: "wineglass.fill")
                detailPill(text: distance, systemImage: "figure.walk")
            }

            Text(status)
                .font(.headline)
                .foregroundStyle(.green.opacity(0.9))

            VStack(spacing: 12) {
                Button {
                    // Directions will be added later.
                } label: {
                    Label("Get Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.98, green: 0.72, blue: 0.32))
                .foregroundStyle(Color(red: 0.08, green: 0.06, blue: 0.08))

                Button {
                    // Nearby refresh will be added later.
                } label: {
                    Label("Refresh Nearby", systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 390, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
    }

    var categorySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Explore by category")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.86))

            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { category in
                    CategoryChip(title: category)
                }
            }
        }
    }

    func detailPill(text: String, systemImage: String) -> some View {
        Label(text, systemImage: systemImage)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white.opacity(0.88))
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.12))
            )
    }
}

struct CategoryChip: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.12))
            )
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
    }
}

#Preview {
    ContentView()
}
