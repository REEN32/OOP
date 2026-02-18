struct UserListStyle: ViewModifier {    
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 100, alignment: .topLeading)
            .background(.ultraThinMaterial)
            .clipShape(.rect(cornerRadius: 10))
    }
}
