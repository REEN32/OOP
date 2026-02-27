extension View {
    @ViewBuilder
    func bankButtonStyle(isSelected: Bool) -> some View {
        if isSelected {
            self
                .buttonStyle(.glass)
        } else {
            self
                .buttonStyle(.bordered)
        }
    }
}
