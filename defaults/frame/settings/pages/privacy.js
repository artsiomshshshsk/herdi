import { div } from "gpui-kit";
import { v_flex } from "gpui-base";
import { telemetry } from "herdr";

import { MONO } from "../ui.js";

export const privacyPage = {
  // A report as it goes out, one line per line of JSON.
  report(t, id, title, about, report) {
    const lines = JSON.stringify(report, null, 2).split("\n");
    return v_flex()
      .w_full()
      .px(16)
      .py(12)
      .gap(4)
      .child(div().text_size(13.5).font_medium().text_color(t.foreground).child(title))
      .when(Boolean(about), (el) => el.child(div().text_size(12).line_height("17px").text_color(t.muted).child(about)))
      .child(
        v_flex()
          .id(id)
          .mt(4)
          .w_full()
          .min_w(0)
          .p(10)
          .rounded(8)
          .border_1()
          .border_color(t.subtleBorder)
          .bg(t.rail)
          .children(lines.map((l) => div().font_family(MONO).text_size(12).line_height("17px").text_color(t.muted).child(l || " "))),
      );
  },

  privacy(t) {
    const rows = [
      this.row(
        t,
        "Telemetry compiled out",
        "Herdi compiles out all usage telemetry, remote feedback uploads, release-notes media downloads, and cloud relay connections. Zero usage data is collected on disk or sent over the network.",
        div().text_size(12).text_color(t.muted).child("Disabled at compile time"),
        "telemetry",
      ),
    ];
    return this.group(t, "Privacy", rows);
  },
};
