# Rolloutly

An app whose features are gated by a remote config.

## Architecture
```mermaid
flowchart TD
    A[User] --> B[Flutter App UI]
    B --> C[ExperimentApp]
    C --> D[FeatureFlagManager]
    D --> E[FeatureConfig Cache]

    F[Mock Config Payloads] --> G[mockConfigProduction]
    F --> H[mockConfigQA]
    G --> D
    H --> D

    D --> I[Parse Config]
    I --> J[FeatureConfig Objects]
    J --> K["isEnabled(userId, featureKey)"]

    K --> L[Kill Switch Check]
    K --> M[Feature Enabled Check]
    K --> N[Deterministic Rollout Bucket]

    L --> O[Theme UI]
    M --> P[Payment Checkout UI]
    N --> Q[AI Chat UI]

    O --> B
    P --> B
    Q --> B
```
- 

## Platform choice 
Flutter

## Working of the App
- Two configurations
  - mockConfigProduction
  - mockConfidQA
    
 Each feature can be controlled using:

- enabled: Turns the feature on or off
- killSwitch: Immediately disables the feature
- rolloutPercentage: Enables the feature for a percentage of users

How does UI behave 
- Select Production or QA config and features status change accordingly
- Upon selecting user the features are shown based on rollout rule(DJB2 Algorithm - Deterministic)

## Run the App and Tests
Clone the repository:
```text
git clone https://github.com/iamsahil08/Rolloutly

cd Rolloutly
```
Install dependencies:
```text
flutter pub get
```
Run the application:
```text
flutter run
```
Run tests - 
```text
flutter test test/feature_flag_manager_test.dart
```
The tests cover:

- Disabled features
- Kill-switch precedence
- Zero-percent rollout
- Full rollout
- Deterministic user assignment
- Unknown feature keys
- Invalid or missing configuration values


## Write-Up

### 1. What did you ask the AI to do, and what did you write or decide yourself?

I asked AI to scaffold the initial app after understanding and clarifying the requirements.

Initially, I was confused about whether to build:

* An application that manages and modifies remote configuration
* A client application that only reads remote configuration and changes feature behaviour

I decided to build the client-side application.

I also generated two configurations:

* `mockConfigProduction`
* `mockConfigQA`

These configurations can be switched interchangeably to test different feature states and rollout percentages.

---

### 2. Where did you override, correct, or discard the AI's output, and why?

AI initially generated a JSON configuration file.

However, using JSON introduced unnecessary overhead because the configuration needed to be parsed and converted into Dart objects.

Since the remote configuration is mocked for this assignment, I replaced the JSON file with a Dart-based mock configuration file.

This is the approach currently used in the project.

---

### 3. What were the biggest trade-offs, and what alternatives did you consider?

#### Single application instead of two applications

One option was to create two applications:

1. An admin application for managing the remote configuration
2. A client-facing application that consumes the configuration

This would have represented a more complete feature-flag platform, but it would also have significantly increased the complexity of the assignment.

I chose to build a single client-facing application to keep the scope focused and easy to evaluate.

#### Limited feature implementation

The application contains three example features.

Most of these features are not fully implemented. Instead, the UI shows:

* Whether the feature is enabled
* Whether the kill switch is active
* Whether the current user falls inside the rollout bucket

The light and dark theme feature is fully implemented and changes the application theme based on the selected configuration.

This keeps the focus on the feature-flag evaluation system rather than unrelated UI implementation.

#### DJB2 instead of MurmurHash3

I chose the DJB2 algorithm for deterministic rollout assignment.

It generates a stable hash in memory and avoids the need to store rollout assignments in a database.

Benefits of DJB2 include:

* Simple implementation
* Deterministic output
* Low computational overhead
* No external dependency

The alternative was MurmurHash3, which generally provides better and more uniform hash distribution.

However, MurmurHash3 is more complex to implement, so I chose DJB2 for the scope of this assignment.

---

### 4. What is missing, or what would you do with another day?

#### Last known good configuration

The application would store the most recent valid configuration locally.

If a new configuration failed to load or contained invalid values, the application could continue using the last known good configuration.

#### Feature monitoring and analytics

To better represent a real-world product, I would add:

* Feature exposure tracking
* Rollout monitoring
* Error analytics
* Crash monitoring
* Feature-specific success metrics

#### Improved rollout hashing

I would replace DJB2 with MurmurHash3 to achieve better hash distribution for larger user populations.

#### More targeted rollouts

The current implementation supports percentage-based rollout only.

A production system could also target users based on:

* Application version
* Operating system
* Geography
* User cohort
* Subscription plan
* Internal or external users

---

### 5. Adoption and safety

Teams should define and own rollouts through structured flag metadata.

An example feature flag could look like this:

```json
{
  "key": "ai_chat",
  "owner": "ai-platform-team",
  "description": "Enables the AI chat entry point",
  "enabled": true,
  "killSwitch": false,
  "rolloutPercentage": 10,
  "environment": "production",
  "createdAt": "2026-07-20",
  "expiresAt": "2026-08-20"
}
```

Each feature flag should have:

* A single owning team
* A documented purpose
* A target environment
* A rollout plan
* Success and rollback criteria
* An expiry or review date
* A named operational contact

#### Guardrails

##### Configuration validation

Before publishing a configuration, the platform should validate that:

* The rollout percentage is between `0` and `100`
* The flag key is unique
* Required ownership metadata is present
* Production changes have an expiry or review date
* The configuration matches a versioned schema
* Invalid field combinations are rejected

For example, the system should reject negative rollout percentages or unknown environments instead of relying on every client SDK to interpret them.

##### Kill switch

The kill switch should override all other rules.

Even when a feature is enabled with a `100%` rollout, activating the kill switch should immediately cause the evaluator to return `false`.

##### Staged rollout

A production rollout should advance gradually:

```text
Internal users → 1% → 5% → 20% → 50% → 100%
```

Each stage should have:

* A minimum observation period
* Defined health metrics
* Success criteria
* Rollback criteria
* The ability to pause immediately

---

### 6. What would you measure to know a rollout is safe to advance?

Before advancing a rollout, the team should define measurable thresholds.

Examples include:

```text
Crash-rate increase < 0.1%
API-error increase < 1%
No statistically meaningful drop in checkout completion
Minimum observation period of 24 hours
```

The exact thresholds would depend on the feature's risk, traffic volume, and business impact.

Useful technical metrics could include:

* Crash-free sessions
* API error rate
* Request latency
* Application startup time
* Feature-specific failure rate
* Application-not-responding rate

Useful product metrics could include:

* Feature exposure count
* Completion rate
* Conversion rate
* Abandonment rate
* User retention
* Support complaints

Metrics should be compared between users who received the feature and users who remained in the control group.

---

### 7. How would you avoid flag debt at scale?

Feature flags should not remain in the codebase indefinitely.

Each flag should have:

* An owner
* A creation date
* An expiry date
* A permanent or temporary classification
* A cleanup task
* A current rollout status

Temporary release and experiment flags should be removed once the rollout is complete and the result is known.

A useful flag lifecycle could be:

```text
Draft
  ↓
Testing
  ↓
Rolling Out
  ↓
Fully Rolled Out
  ↓
Cleanup Required
  ↓
Archived
```

The platform should regularly identify:

* Expired flags
* Flags without owners
* Flags at `0%` for too long
* Flags at `100%` for too long
* Flags that are no longer evaluated
* Flags whose cleanup deadline has passed

A feature flag should not be considered complete when it reaches `100%`.

It should be considered complete only after the obsolete code path, conditional checks, related tests, and configuration entries have been cleaned up.
