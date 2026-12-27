package com.example.sdk;

/** What secure storage asks the platform key store for. The rules live here, once, for every platform. */
public record KeySpec(String algorithm, int sizeInBits, String purpose, boolean exportable) {

    /** The device key: EC P-256, for signing, private key never leaves the key store. */
    public static KeySpec deviceKey() {
        return new KeySpec("EC", 256, "sign", false);
    }
}
