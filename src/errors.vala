/*
 * Copyright (C) 2025-2026 Vladimir Romanov <rirusha@altlinux.org>
 * 
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 * 
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 * 
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see
 * <https://www.gnu.org/licenses/gpl-3.0-standalone.html>.
 * 
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

public errordomain ACC.AError {
    UNKNOWN,
    INTERNAL,
    FAILED,
    DATA,
    IO,
    APM;

    public static AError from_error (Error e) {
        if (e is IOError) {
            var regex = /^GDBus\.Error:org\.altlinux\.APM\.Error\.[A-Za-z]+:\s+(.*)$/;  // vala-lint=space-before-paren
            MatchInfo mi;
            if (regex.match (e.message, 0, out mi)) {
                return new AError.APM (mi.fetch (1));
            }

            return new AError.IO ("IO Error: %s", e.message);
        } else if (e is DBusError) {
            return from_dbus_error ((DBusError) e);
        } else if (e is Serialize.Error) {
            return new AError.DATA ("Data Error: %s", e.message);
        } else {
            warning ("Unknown error: %s::%s", e.domain.to_string (), e.message);
            return new AError.INTERNAL (_("Internal error"));
        }
    }

    static AError from_dbus_error (DBusError e) {
        string[] parts = e.message.replace ("GDBus.Error:org.freedesktop.DBus.Error.", "").split (":");
        string name = parts[0];
        string message = parts[1];

        switch (name) {
            case "InvalidArgs":
            case "NoSuchObject":
            case "UnknownMethod":
            case "UnknownInterface":
                error (message);
            case "Failed":
                return new AError.FAILED (message);
            default:
                return new AError.UNKNOWN (message);
        }
    }
}

namespace ACC {

    Adw.StatusPage build_error_page (string title, Error? e) {
        return new Adw.StatusPage () {
            title = title,
            description = e?.message
        };
    }

    void show_error_on_stack (string title, Error? e, Gtk.Stack stack) {
        const string EPN = "_error-page";

        var sp = build_error_page (title, e);

        var error_page = stack.get_child_by_name (EPN);
        if (error_page != null) {
            stack.remove (error_page);
        }
        stack.add_named (sp, EPN);
        stack.visible_child_name = EPN;
    }
}
