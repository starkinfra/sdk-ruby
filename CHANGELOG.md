# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to the following versioning pattern:

Given a version number MAJOR.MINOR.PATCH, increment:

- MAJOR version when the **API** version is incremented. This may include backwards incompatible changes;
- MINOR version when **breaking changes** are introduced OR **new functionalities** are added in a backwards compatible manner;
- PATCH version when backwards compatible bug **fixes** are implemented.


## [Unreleased]

## [0.10.0] - 2026-12-18
### Changed
- starkcore to v0.7.0, which uses starkbank-ecdsa v3.0.0 (P-256 and P-384 support, hedged RFC 6979 nonces and low-S signatures; secp256k1 keys keep working as before)

## [0.9.0] - 2026-12-15
### Added
- PublicKey resource with query and page methods
### Changed
- starkcore to v0.6.0, which verifies signatures against every Stark public key the API lists (up to 10), not only the newest

## [0.8.0] - 2026-12-01
### Added
- CreditNote::TemplateReplacements sub-resource and template_replacements parameter to CreditNote, with free keys that fill the contract template placeholders (a raw hash is still accepted and sends the same payload)
- IssuingCard.update_multi method, to update several cards in one request (PATCH /v2/issuing-card)
- holder_name, holder_tax_id and holder_external_id parameters to IssuingCard.update, to assign a holder to a pending card
### Changed
- holder_name, holder_tax_id and holder_external_id are optional in IssuingCard, so a physical card can be created without a holder

## [0.7.0] - 2026-11-13
### Added
- PixKeyHolmes::Log sub-resource
- PixKeyHolmes get method
- dispute_id attribute to PixRequest resource
- PixSubscriptionBacenId utility to generate Pix subscription bacenIds
- EndToEndId and BacenId utilities
- CreditHolmes::Log sub-resource
- IssuingToken::Log sub-resource
- IssuingTokenActivation resource
- Ledger resource
- Ledger Log sub-resource
- LedgerTransaction resource
- PixUser resource
- PixPullSubscription.parse method
- BusinessAccountRequest resource
- pdf and payment methods to CreditNote resource
- resend_token method to CreditSigner resource
- update method to IssuingPurchase resource
- IndividualAccountRequest resource
- IndividualAccountRequest::Address sub-resource
- IndividualAccountAttachment resource
- data, description, due, expired and jws attributes to BrcodePreview resource
- bacen_id attribute to PixChargeback resource
- bacen_id attribute to PixClaim resource
- bacen_id, fraud_id, fraud_type and method attributes to PixInfraction resource
- description attribute to PixReversal resource
- chunk_count attribute to PixStatement resource
- type attribute to StaticBrcode resource
### Changed
- nominal_amount and amount parameters to conditionally required to CreditNotePreview sub-resource
### Fixed
- parse method in PixReversal resource, which called the core parser directly and skipped the SDK version and host settings
- verify method in DynamicBrcode resource and parse method in PixRequest resource, which called the core parser directly
- cancel method in IssuingHolder resource, which called the core client directly
- BacenId, EndToEndId, ReturnId and PixSubscriptionBacenId date generated in UTC instead of the machine timezone
- PixInfraction.update now receives fraud_type, which is required when result is "agreed"
### Removed
- IndividualDocument resource and its Log: no API route serves them

## [0.6.0] - 2026-07-16
### Added
- BusinessIdentity and BusinessAttachment resources
- BrcodePreview::Subscription sub-resource
- PixPullSubscription resource
- PixPullRequest resource
- IssuingStockRule resource
- PixFraud resource
- PixKeyHolmes resource
- PixInternalTransactionReport resource
- PixDispute resource
- rules and debtor_workspace_id attributes to CreditNote resource
- IssuingToken resource
- IssuingTokenRequest sub-resource
- IssuingTokenDesign resource
- IssuingBillingInvoice resource
- IssuingBillingTransaction resource
- installment_count attribute to IssuingPurchase resource
- priority and reason attributes to PixRequest resource
### Changed
- minimum required Ruby version to 3.0
- dispute_id, is_monitoring_required, reversal_account_number, reversal_account_type, reversal_bank_code, reversal_branch_code and reversal_tax_id attributes to PixChargeback resource
- amount and dispute_id attributes and required operator_email and operator_phone parameters to PixInfraction resource
### Fixed
- camelCase files

## [0.5.1] - 2024-09-27
### Fixed
- timeout and resource parameter

## [0.5.0] - 2024-07-20
### Added
- request methods
- merchant_category_type, description and holder_id attributes to IssuingPurchase resource
### Changed
- sender_tax_id and receiver_tax_id parameters to DynamicBrcode resource

## [0.4.0] - 2023-06-19
### Added
- metadata attribute to IssuingPurchase resource

## [0.3.0] - 2023-05-11
### Added
- IndividualDocument resource
- IndividualIdentity resource
- CreditHolmes resource
- IssuingDesign resource
- IssuingEmbossingRequest resource
- IssuingRestock resource
- IssuingStock resource
- pin attribute to update method in IssuingCard resource
- product_id attribute to IssuingPurchase resource
- payer_id and end_to_end_id parameter to BrcodePreview resource
- cashier_bank_code and description parameter to StaticBrcode resource
### Changed
- change nominal_amount and amount parameter to conditionally required to CreditNote resource

## [0.2.0] - 2022-10-04
### Added
- StaticBrcode resource
- BrcodePreview resource
- DynamicBrcode resource
- CardMethod sub-resource
- CreditPreview sub-resource
- MerchantCountry sub-resource
- MerchantCategory sub-resource
- CreditNotePreview sub-resource
- flow attribute to PixChargeback resource
- tags parameter to PixClaim, PixInfraction, Pix Chargeback resources
- tags parameter to query and page methods in PixChargeback, PixClaim and PixInfraction resources
- agent parameter to query and page methods in PixInfraction and PixChargeback resources
- expand parameter to create, get, query and page methods in IssuingHolder resource
- tax_amount and nominal_interest attributes to return only in CreditNote resource
- code attribute to IssuingProduct resource
- zip_code, purpose, is_partial_allowed, card_tags and holder_tags attributes to IssuingPurchase resource
- brcode, link and due attributes to IssuingInvoice resource
### Changed
- IssuingBin resource to IssuingProduct
- fine and interest attributes to return only in CreditNote::Invoice sub-resource
- expiration from returned-only attribute to optional parameter in the CreditNote resource
- settlement parameter to funding_type and client parameter to holder_type in Issuing Product resource
- bank_code parameter to claimer_bank_code in PixClaim resource
- agent parameter to flow in PixClaim and PixInfraction resources
- agent parameter to flow on query and page methods in PixClaim resource
- Creditnote.Signer sub-resource to CreditSigner resource
### Removed
- IssuingAuthorization resource
- category parameter from IssuingProduct resource
- bank_code attribute from PixReversal resource
- agent parameter from PixClaim::Log resource
- bacen_id parameter from PixChargeback and PixInfraction resources

## [0.1.0] - 2022-06-03
### Added
- credit receiver's billing address on CreditNote

## [0.0.3] - 2022-05-31
### Added
- Webhook subscriptions
- Webhook Events
- PixClaim resource for Indirect and Direct Participants
- PixKey resource for Indirect and Direct Participants
- PixInfraction resource for Indirect and Direct Participants
- PixChargeback resource for Indirect and Direct Participants
- PixDomain resource for Indirect and Direct Participants
- CreditNote resource for money lending with Stark Infra's endorsement
- IssuingAuthorization resource for Sub Issuers
- IssuingBalance resource for Sub Issuers
- IssuingBin resource for Sub Issuers
- IssuingCard resource for Sub Issuers
- IssuingHolder resource for Sub Issuers
- IssuingInvoice resource for Sub Issuers
- IssuingPurchase resource for Sub Issuers
- IssuingTransaction resource for Sub Issuers
- IssuingWithdrawal resource for Sub Issuers

## [0.0.2] - 2022-02-24
### Fixed:
- Fix workspace import error

## [0.0.1] - 2022-02-24
### Added
- PixRequest resource for Indirect and Direct Participants
- PixReversal resource for Indirect and Direct Participants
- PixDirector resource for Direct Participants
- PixBalance resource for Indirect and Direct Participants
- PixStatement resource for Direct Participants
- Event resource for webhook receptions
