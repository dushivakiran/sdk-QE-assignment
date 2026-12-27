//@skD
package com.example.sdk;

import static io.cucumber.junit.platform.engine.Constants.FILTER_TAGS_PROPERTY_NAME;
import static io.cucumber.junit.platform.engine.Constants.GLUE_PROPERTY_NAME;
import static io.cucumber.junit.platform.engine.Constants.PLUGIN_PROPERTY_NAME;

import org.junit.platform.suite.api.ConfigurationParameter;
import org.junit.platform.suite.api.IncludeEngines;
import org.junit.platform.suite.api.SelectClasspathResource;
import org.junit.platform.suite.api.Suite;

/** Runs the shared L3 feature files from the sdk-tests jar against this platform's SDK. */
@Suite
@IncludeEngines("cucumber")
@SelectClasspathResource("features/L3")
@ConfigurationParameter(key = GLUE_PROPERTY_NAME, value = "com.example.sdk.steps")
@ConfigurationParameter(key = FILTER_TAGS_PROPERTY_NAME, value = "@android")
@ConfigurationParameter(key = PLUGIN_PROPERTY_NAME, value = "pretty, html:build/reports/cucumber/L3.html")
public class L3FeatureTest {
}
