package com.example.sdk;

import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import java.security.GeneralSecurityException;
import java.security.KeyPairGenerator;
import java.security.KeyStore;
import java.security.cert.Certificate;

/** Production key store, backed by the Android Keystore. Tested on real devices at L4. */
public final class AndroidKeystore implements PlatformKeyStore {

    private static final String PROVIDER = "AndroidKeyStore";

    @Override
    public byte[] generateKeyPair(String alias, KeySpec spec) {
        // Translates the SDK's KeySpec into Android Keystore terms.
        // Keystore private keys are never exportable, so exportable=true cannot be honoured.
        if (spec.exportable() || !"EC".equals(spec.algorithm()) || !"sign".equals(spec.purpose())) {
            throw new IllegalArgumentException("Unsupported key spec " + spec);
        }
        try {
            KeyGenParameterSpec keystoreSpec = new KeyGenParameterSpec.Builder(
                    alias, KeyProperties.PURPOSE_SIGN | KeyProperties.PURPOSE_VERIFY)
                    .setKeySize(spec.sizeInBits())
                    .setDigests(KeyProperties.DIGEST_SHA256)
                    .build();
            KeyPairGenerator generator = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, PROVIDER);
            generator.initialize(keystoreSpec);
            return generator.generateKeyPair().getPublic().getEncoded();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("Could not generate key " + alias, e);
        }
    }

    @Override
    public byte[] publicKey(String alias) {
        try {
            KeyStore keyStore = KeyStore.getInstance(PROVIDER);
            keyStore.load(null);
            Certificate certificate = keyStore.getCertificate(alias);
            return certificate == null ? null : certificate.getPublicKey().getEncoded();
        } catch (Exception e) {
            throw new IllegalStateException("Could not read key " + alias, e);
        }
    }
}
