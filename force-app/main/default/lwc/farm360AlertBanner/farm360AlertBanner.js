/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement, wire } from 'lwc';
import getActiveAlerts from '@salesforce/apex/Farm360AlertController.getActiveAlerts';

const DISTRICTS = ['All', 'Nashik', 'Pune', 'Ahmednagar', 'Satara'];

export default class Farm360AlertBanner extends LightningElement {
    district = 'All';
    alerts = [];
    hasError = false;

    @wire(getActiveAlerts, { district: '$district' })
    wiredAlerts({ data, error }) {
        if (data) {
            this.alerts = data.map((a, i) => ({ ...a, key: `${a.district}-${a.crop}-${i}` }));
            this.hasError = false;
        } else if (error) {
            this.alerts = [];
            this.hasError = true;
        }
    }

    get options() {
        return DISTRICTS.map((d) => ({ value: d, label: d, selected: d === this.district }));
    }

    get hasAlerts() {
        return this.alerts.length > 0;
    }

    // Renders nothing when there are no alerts or on error. Once the farmer has picked a district,
    // the picker stays so they can switch back.
    get show() {
        return !this.hasError && (this.hasAlerts || this.district !== 'All');
    }

    handleDistrict(event) {
        this.district = event.target.value;
    }
}