/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement } from "lwc";

const labels = {
  heading: "How Farm360 works",
  stepPrefix: "Step",
  steps: [
    "Describe the problem",
    "Get a plan with weather check",
    "Expert review if serious",
    "We follow up and warn your district"
  ]
};

export default class Farm360HowItWorks extends LightningElement {
  static renderMode = "light";

  labels = labels;

  get steps() {
    return labels.steps.map((text, index) => ({
      key: `step-${index + 1}`,
      number: index + 1,
      text,
      ariaLabel: `${labels.stepPrefix} ${index + 1}: ${text}`
    }));
  }
}