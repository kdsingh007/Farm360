/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
import { LightningElement } from 'lwc';
import basePath from '@salesforce/community/basePath';

export default class Farm360Footer extends LightningElement {
    get promiseUrl() {
        return `${basePath}/about-privacy`;
    }
}