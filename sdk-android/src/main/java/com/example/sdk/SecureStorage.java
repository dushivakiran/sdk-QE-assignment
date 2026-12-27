package com.example.sdk;

/** Secure storage module: owns the SDK's keys. */
public final class SecureStorage {

    public static final String DEVICE_KEY_ALIAS = "sdk.device.key";

    private final PlatformKeyStore keyStore;

    SecureStorage(PlatformKeyStore keyStore) {
        this.keyStore = keyStore;
    }

    /** Returns the device public key, generating the key pair once. */
    byte[] createDeviceKey() {
        byte[] existing = keyStore.publicKey(DEVICE_KEY_ALIAS);
        return existing != null ? existing : keyStore.generateKeyPair(DEVICE_KEY_ALIAS, KeySpec.deviceKey());
    }

    /** The device public key, or null before activation. */
    public byte[] deviceKey() {
        return keyStore.publicKey(DEVICE_KEY_ALIAS);
    }
}
