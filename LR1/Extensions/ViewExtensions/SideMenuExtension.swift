extension View {
    func sideMenu(proxy: GeometryProxy) -> some View {
        modifier(SideMenu(proxy: proxy))
    }
}
