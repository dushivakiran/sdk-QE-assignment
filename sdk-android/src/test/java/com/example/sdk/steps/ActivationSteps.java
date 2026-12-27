//@skD
package com.example.sdk.steps;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;

import com.example.sdk.KeySpec;
import com.example.sdk.SecureSdk;
import com.example.sdk.SecureStorage;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.List;

/** Step definitions for features/L3/activation_key_generation.feature. Cucumber creates one instance per scenario. */
public class ActivationSteps {

    private final InMemoryKeyStore keyStore = new InMemoryKeyStore();
    private final SecureSdk sdk = new SecureSdk(keyStore);

    @Given("the SDK is not activated")
    public void theSdkIsNotActivated() {
        assertFalse(sdk.isActivated());
    }

    @When("the app activates the SDK")
    public void theAppActivatesTheSdk() {
        sdk.activate();
    }

    @Then("secure storage asked the OS for a non-exportable EC P-256 signing key")
    public void secureStorageAskedTheOsForTheDeviceKey() {
        KeySpec expected = new KeySpec("EC", 256, "sign", false);
        assertEquals(List.of(new InMemoryKeyStore.Request(SecureStorage.DEVICE_KEY_ALIAS, expected)), keyStore.requests());
    }

    @Then("the SDK can read back the device public key")
    public void theSdkCanReadBackTheDevicePublicKey() {
        assertNotNull(sdk.secureStorage().deviceKey());
    }
}
