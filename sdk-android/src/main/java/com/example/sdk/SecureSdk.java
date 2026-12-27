package com.example.sdk;

/** Public entry point of the SDK. */
public final class SecureSdk {

    public static final String VERSION = "1.0.0";

    private final SecureStorage secureStorage;
    private final Activation activation;

    public SecureSdk() {
        this(new AndroidKeystore());
    }

    public SecureSdk(PlatformKeyStore keyStore) {
        secureStorage = new SecureStorage(keyStore);
        activation = new Activation(secureStorage);
    }

    public SecureStorage secureStorage() {
        return secureStorage;
    }

    public boolean isActivated() {
        return activation.isActivated();
    }

    public ActivationResult activate() {
        return activation.activate();
    }
}
