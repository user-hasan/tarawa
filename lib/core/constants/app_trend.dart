/// Direction of a KPI change as a *tone*, not a mathematical sign.
///
/// A falling value can be good news (for example lower turbidity), so widgets
/// never infer the colour from `value < previous`. The caller states the tone
/// explicitly and the widget only maps it to a colour and an arrow.
enum AppTrendTone { positive, negative, neutral }
