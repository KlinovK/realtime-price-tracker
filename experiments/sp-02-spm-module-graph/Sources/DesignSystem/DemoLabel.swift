import SwiftUI

public struct DemoLabel: View {
    public let title: String
    public init(_ title: String) { self.title = title }
    public var body: some View { Text(title) }
}
