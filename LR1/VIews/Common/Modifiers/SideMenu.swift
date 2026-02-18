struct SideMenu: ViewModifier {
    let proxy: GeometryProxy
    
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: proxy.size.width * 0.3, maxHeight: .infinity)
            .background(.thinMaterial)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 0,
                 bottomLeadingRadius: 0,
                 bottomTrailingRadius: 20,
                 topTrailingRadius: 20))
    }
}
