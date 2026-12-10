import { BaseClientSideWebPart } from '@microsoft/sp-webpart-base';

export default class LabNoticeWebPart extends BaseClientSideWebPart<Record<string, never>> {
  public render(): void {
    this.domElement.textContent = 'Contoso training notice – V1';
  }
}
