# @skD
@L3 @B3 @B5 @android @ios @activation @secure-storage
Feature: Device key generation during SDK activation
  During activation, the SDK creates its device key pair through secure storage.

  Scenario: Activation generates the device key in secure storage
    Given the SDK is not activated
    When the app activates the SDK
    Then secure storage asked the OS for a non-exportable EC P-256 signing key
    And the SDK can read back the device public key
