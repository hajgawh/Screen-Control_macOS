import SwiftUI

struct Mark: View {
    var body: some View {
        GeometryReader { geometry in
            let unit = geometry.size.width / 100
            ZStack {
                RoundedRectangle(cornerRadius: 23 * unit)
                    .fill(LinearGradient(colors: [Color(red: 0.12, green: 0.73, blue: 0.94), Color(red: 0.12, green: 0.22, blue: 0.76)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 6 * unit).stroke(.white, lineWidth: 5 * unit)
                    .frame(width: 62 * unit, height: 42 * unit).offset(y: -7 * unit)
                Capsule().fill(.white).frame(width: 26 * unit, height: 5 * unit).offset(y: 25 * unit)
                Capsule().fill(.mint).frame(width: 34 * unit, height: 17 * unit)
                    .overlay(alignment: .trailing) { Circle().fill(.white).padding(2.5 * unit) }
                    .offset(x: 21 * unit, y: 13 * unit)
            }
        }
    }
}
