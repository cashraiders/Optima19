# Camberworks timing tower

The iPhone sends the catalog car, circuit, anonymous run ID and lap time over WebSocket. The tower keeps the fastest ten laps for each circuit in Netlify Blobs. Both the iPhone community board and the web page at the project URL show the same results. Local workshop history and queued times survive app restarts.

## Publish the folder

1. Sign in to a Netlify team with Netlify Server access. Netlify currently offers Server on credit-based plans, including Free.
2. Open [Netlify Drop](https://app.netlify.com/drop) and drop the **whole Backend folder**. The build uses the included package lock, Node 24, and netlify.toml. The authenticated uploader builds the Node project and discovers netlify/server/index.mjs.
3. Use the existing Netlify project serving the custom domain `car.cartuninggarage.com`. The iPhone Release build connects to `wss://car.cartuninggarage.com/v1/timing`. The public web page connects to the same path on its own host.
4. Open the [production timing tower](https://car.cartuninggarage.com/). It should show **Live**. The [health endpoint](https://car.cartuninggarage.com/api/health) reports the service identifier, protocol version and socket path. In the iPhone app, open **Workshop → Workshop office → Timing tower → Community** to view the same standings.

Use a public production project so the app can reach it. Anonymous static uploads and uploads containing only the public folder publish web assets. The game server requires a Netlify build. The folder contains no account credentials. Players complete no setup.

As an alternative, from this folder use Node 24 or newer and Netlify CLI 27.17.0 or newer. Run `npm ci`, link the existing Netlify project that serves the custom domain, then run `netlify deploy --prod`.

[Netlify Drop](https://docs.netlify.com/start/quickstarts/netlify-drop-quickstart/) · [Netlify Server deployment](https://docs.netlify.com/build/server/get-started/) · [WebSocket lifecycle](https://docs.netlify.com/build/server/real-time/) · [Netlify Blobs](https://docs.netlify.com/build/data-and-storage/netlify-blobs/)

## Local verification

From this folder run npm ci and npm test. The three tests cover WebSocket delivery to two clients, validation, duplicate submissions, concurrent ranking and persisted recovery. The production entry point is also exercised through the official Netlify Blobs emulator with fresh and conditional writes. npm start runs the timing API locally at ws://127.0.0.1:8787/v1/timing with persistent data in .timing-data. If port 8787 is occupied, the local runner automatically uses loopback port 43871. A Debug iPhone Simulator build automatically checks that local service when it needs a connection, then uses its WebSocket. If it is unavailable the simulator selects the production address. Physical devices and Release builds always use the secure production address. To serve the web page alongside the API locally, use netlify dev.

The app queues competitive times while offline and resumes on foreground. It opens a connection when a lap is queued or a player views the tower. Once all waiting laps are acknowledged it disconnects unless the tower is open. Local workshop times remain available during hosting outages.
