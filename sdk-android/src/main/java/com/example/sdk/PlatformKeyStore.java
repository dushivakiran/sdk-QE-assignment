package com.example.sdk;

/** The platform key store. Private keys never leave it; only public keys are returned. */
public interface PlatformKeyStore {

    byte[] generateKeyPair(String alias, KeySpec spec);

    /** The public key for the alias, or null if there is none. */
    byte[] publicKey(String alias);
}
