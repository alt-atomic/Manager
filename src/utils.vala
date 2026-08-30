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

using ACC.Objects;

namespace ACC {
    internal const int DBUS_TIMEOUT = 600000;

    internal bool is_atomic () {
        //  TODO
        return true;
    }

    internal bool has_distrobox () {
        //  TODO
        return File.new_for_path ("/usr/bin/distrobox").query_exists ();
    }

    internal async ImageInspect? inspect_remote_image (
        string name,
        GLib.Cancellable? cancellable = null
    ) throws GLib.Error {
        var sp = new Subprocess.newv (
            {
                "skopeo",
                "inspect",
                @"docker://$name"
            },
            SubprocessFlags.STDOUT_PIPE
        );

        string? res;
        yield sp.communicate_utf8_async (null, cancellable, out res, null);

        if (res == null) {
            return null;
        }

        return yield Serialize.JsonWorker.simple_from_json_async<ImageInspect> (res);
    }

    void show_toast_message (string message) {
        var gapp = GLib.Application.get_default ();
        if (gapp != null) {
            var app = (ACC.Application) gapp;
            if (app.active_window != null) {
                ((ACC.Window) app.active_window).show_message (message); 
            }
        }
    }
}
