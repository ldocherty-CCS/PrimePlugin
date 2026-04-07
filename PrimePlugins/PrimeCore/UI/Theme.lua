-- PrimePlugin Theme System
-- Centralized colors, fonts, and layout constants for consistent UI

_G.PrimeTheme = {
    Colors = {
        -- Backgrounds
        Background = Turbine.UI.Color(0.125, 0.125, 0.125),
        BackgroundMedium = Turbine.UI.Color(0.20, 0.20, 0.20),
        BackgroundLight = Turbine.UI.Color(0.30, 0.30, 0.30),
        BackgroundHover = Turbine.UI.Color(0.35, 0.35, 0.35),

        -- Borders
        Border = Turbine.UI.Color(0, 0, 0),
        BorderLight = Turbine.UI.Color(0.25, 0.25, 0.25),

        -- Accent
        Accent = Turbine.UI.Color(1, 0.6, 0),         -- Prime orange #FF9900
        AccentDim = Turbine.UI.Color(0.8, 0.48, 0),    -- Dimmed accent
        AccentBright = Turbine.UI.Color(1, 0.75, 0.2),  -- Bright accent

        -- Text
        Text = Turbine.UI.Color(1, 1, 1),
        TextDim = Turbine.UI.Color(0.7, 0.7, 0.7),
        TextMuted = Turbine.UI.Color(0.5, 0.5, 0.5),

        -- Status
        Success = Turbine.UI.Color(0.2, 0.8, 0.2),
        Warning = Turbine.UI.Color(1, 0.6, 0),
        Error = Turbine.UI.Color(0.8, 0.15, 0.15),

        -- Health/Power bars
        HealthBar = Turbine.UI.Color(0.1, 0.6, 0.1),
        PowerBar = Turbine.UI.Color(0.1, 0.3, 0.8),
        TemporaryBar = Turbine.UI.Color(0.7, 0.7, 0.2),
    },

    Fonts = {
        Title = Turbine.UI.Lotro.Font.BookAntiquaBold24,
        Subtitle = Turbine.UI.Lotro.Font.BookAntiquaBold19,
        Body = Turbine.UI.Lotro.Font.Verdana16,
        Small = Turbine.UI.Lotro.Font.Verdana14,
        Tiny = Turbine.UI.Lotro.Font.Verdana12,
        Mono = Turbine.UI.Lotro.Font.FixedSys15,
    },

    Layout = {
        -- Options Window
        OptionsWidth = 1100,
        OptionsHeight = 570,
        SidebarWidth = 200,
        ContentPadding = 10,
        ButtonHeight = 32,
        BorderWidth = 2,

        -- General
        IconSize = 16,
        DefaultIconScale = 1.33,
        Spacing = 5,
    },
}
