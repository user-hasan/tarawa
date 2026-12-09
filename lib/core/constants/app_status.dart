/// Semantic status values shared by feedback components.
///
/// This enum lives in `core/constants` instead of the theme layer so that
/// domain and presentation code can refer to a status without depending on a
/// specific `ThemeData` implementation. The theme only provides the colour
/// mapping.
enum AppStatus { success, warning, danger, info }
