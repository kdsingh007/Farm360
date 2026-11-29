/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement, api } from "lwc";
import basePath from "@salesforce/community/basePath";

const labels = {
  title: "Browse solved problems",
  body: "See how other farmers fixed tomato problems like yours.",
  linkText: "Open the library",
  linkAria: "Browse solved problems in the Farm360 library"
};

const DEFAULT_URL = "/library";

export default class Farm360LibraryLink extends LightningElement {
  static renderMode = "light";

  /** Site-relative path (e.g. /library) or an absolute URL; set in Experience Builder. */
  @api url = DEFAULT_URL;

  labels = labels;

  get href() {
    const target = (this.url || DEFAULT_URL).trim();
    if (/^https?:\/\//i.test(target)) {
      return target;
    }
    const path = target.startsWith("/") ? target : `/${target}`;
    const base = (basePath || "").replace(/\/$/, "");
    return `${base}${path}`;
  }
}