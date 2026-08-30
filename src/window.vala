/* Copyright (C) 2025-2026 Vladimir Romanov <rirusha@altlinux.org>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

[GtkTemplate (ui = "/org/altlinux/Software/ui/window.ui")]
public sealed class ACC.Window: Adw.ApplicationWindow {

    [GtkChild]
    unowned Adw.NavigationView nav_view;
    [GtkChild]
    unowned Adw.ToastOverlay toast_overlay;

    const ActionEntry[] ACTION_ENTRIES = {
        { "preferences", on_preferences_action },
        { "about", on_about_action },
    };

    public Window (ACC.Application app) {
        Object (application: app);
    }

    construct {
        var settings = new Settings (Config.APP_ID);

        var entries = ACTION_ENTRIES;

        if (is_atomic ()) {
            entries += ActionEntry () {
                name = "system-settings",
                activate = on_system_settings
            };
        }

        add_action_entries (entries, this);

        settings.bind ("window-width", this, "default-width", SettingsBindFlags.DEFAULT);
        settings.bind ("window-height", this, "default-height", SettingsBindFlags.DEFAULT);
        settings.bind ("window-maximized", this, "maximized", SettingsBindFlags.DEFAULT);
    }

    public void show_message (string message) {
        toast_overlay.add_toast (new Adw.Toast (message));
    }

    void on_preferences_action () {
        new PreferencesDialog ().present (this);
    }

    void on_about_action () {
        build_about ().present (this);
    }

    void on_system_settings () {
        nav_view.push (new Adw.NavigationPage (new SystemPageContent (), _("System settings")));
    }
}
