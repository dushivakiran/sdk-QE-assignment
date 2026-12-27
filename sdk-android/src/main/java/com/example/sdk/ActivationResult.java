package com.example.sdk;

public final class ActivationResult {

    private final byte[] publicKey;

    ActivationResult(byte[] publicKey) {
        this.publicKey = publicKey;
    }

    public byte[] publicKey() {
        return publicKey;
    }
}
