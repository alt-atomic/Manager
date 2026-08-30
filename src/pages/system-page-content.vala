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

[GtkTemplate (ui = "/org/altlinux/Software/ui/system-page-content.ui")]
public sealed class ACC.SystemPageContent: Adw.BreakpointBin {

    [GtkChild]
    unowned Gtk.Label image_name_label;
    [GtkChild]
    unowned Gtk.ListBoxRow image_row;
    [GtkChild]
    unowned Gtk.Stack stack;

    construct {
        refresh.begin ();
    }

    [GtkCallback]
    async void refresh () {
        stack.visible_child_name = "loading";

        Objects.Config? system_config;
        try {
            system_config = yield SystemModule.get_inst ().image_get_config ();
        } catch (Error e) {
            show_error_on_stack (
                _("Can’t load system configuration"),
                e, stack
            );
            return;
        }

        var current_image = system_config.image;
        var current_info = yield Software.get_system_image_info (current_image);

        if (current_info == null) {
            show_error_on_stack (
                _("Can’t get current image info"),
                null, stack
            );
            return;
        }

        Objects.ImageInspect? remote_info = null;
        try {
            remote_info = yield inspect_remote_image (current_image);
        } catch (Error e) {
            show_toast_message (_("Can’t load remote image info"));
        }

        image_name_label.label = current_image;

        if (remote_info != null) {
            if (current_info.digest != remote_info.digest) {
                image_row.activatable = true;
                image_row.add_css_class ("suggested-action");
            }
        }

        stack.visible_child_name = "content";

        message ("CURRENT_VERSION: %s", current_info.labels["org.opencontainers.image.version"]);
        message ("NEW_VERSION %s", remote_info.labels["org.opencontainers.image.version"]);
    }
}
