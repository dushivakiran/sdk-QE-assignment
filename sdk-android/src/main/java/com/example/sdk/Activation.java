package com.example.sdk;

/** Activation module: activating the SDK creates the device key through secure storage. */
final class Activation {

    private final SecureStorage secureStorage;
    private boolean activated;

    Activation(SecureStorage secureStorage) {
        this.secureStorage = secureStorage;
    }

    boolean isActivated() {
        return activated;
    }

    ActivationResult activate() {
        byte[] publicKey = secureStorage.createDeviceKey();
        activated = true;
        return new ActivationResult(publicKey);
    }
}
