//@skD - "written by me, refined with AI
package com.example.sdk.steps;

import com.example.sdk.KeySpec;
import com.example.sdk.PlatformKeyStore;
import java.security.GeneralSecurityException;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * L3 stand-in for the Android Keystore, which does not exist on the JVM. Real keys, kept in memory.
 * It also records every request, so a test can check what the SDK asked the OS for.
 */
public class InMemoryKeyStore implements PlatformKeyStore {

    /** One call to generateKeyPair, as the OS would have received it. */
    public record Request(String alias, KeySpec spec) {}

    private final Map<String, KeyPair> keys = new HashMap<>();
    private final List<Request> requests = new ArrayList<>();

    @Override
    public byte[] generateKeyPair(String alias, KeySpec spec) {
        requests.add(new Request(alias, spec));
        try {
            KeyPairGenerator generator = KeyPairGenerator.getInstance(spec.algorithm());
            generator.initialize(spec.sizeInBits());
            KeyPair pair = generator.generateKeyPair();
            keys.put(alias, pair);
            return pair.getPublic().getEncoded();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }

    @Override
    public byte[] publicKey(String alias) {
        KeyPair pair = keys.get(alias);
        return pair == null ? null : pair.getPublic().getEncoded();
    }

    public List<Request> requests() {
        return requests;
    }
}
