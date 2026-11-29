/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement } from "lwc";

const labels = {
  heading: "Our promise to you",
  promise:
    "Your advice is free. We never share your personal data without your consent. Companies only see anonymous district trends."
};

export default class Farm360TrustNotice extends LightningElement {
  static renderMode = "light";

  labels = labels;
}