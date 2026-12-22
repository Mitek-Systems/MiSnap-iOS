# Your backend

[Digital Identity](README.md) › Your backend

For the developer of your app's backend. The app never talks to Mitek: your backend makes the Mitek calls and passes their results to the app. For the whole flow, see [2. How it works](integration_guide.md#2-how-it-works).

Your backend makes four [Mitek Identity Cloud API](https://docs.us.mitekcloud.com/#digital-identity) calls. The API reference has the endpoints, authentication, request and response schemas, and errors. `startVerification` and `awaitVerification` are the app's closures that call your backend, see [4. Create a session](integration_guide.md#4-create-a-session).

| Call | When | Your backend |
| :----- | :----- | :----- |
| [Digital Identity - List Providers](https://docs.us.mitekcloud.com/#digital-identity-list-providers) | Before creating a session | Returns the Providers List JSON to the app, unchanged |
| [Digital Identity - Start Flow](https://docs.us.mitekcloud.com/#digital-identity-start-flow) | In `startVerification` | Sends the app's payload base64-encoded in the `payload` field. Returns the response (the verification session JSON) to the app, unchanged |
| [Digital Identity - Poll Session](https://docs.us.mitekcloud.com/#digital-identity-poll-session) | In `awaitVerification` | Polls until the status is `Completed` (return) or `Failed`, `Expired` or `Cancelled` (throw) |
| [Digital Identity - Get User Info](https://docs.us.mitekcloud.com/#digital-identity-get-user-info) | After the session is `Completed` | Gets the verification result. The user is verified only if `judgement` is `Authentic` |

* The SDK doesn't time out `awaitVerification`. Wait `polling.intervalMs` from the Start Flow response between polls, until a final status. Stop at `expiresAt` or after `polling.maxDurationMs`. Report failed, expired and cancelled sessions to the app and throw on them: otherwise the Status screen stays open until the user closes it.
* Tie each `sessionId` to the signed-in user on your backend, and accept results only for that user's sessions.

---

Back to [Integration Guide](integration_guide.md).
