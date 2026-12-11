Basically a site that takes data from [rocketlaunch.live's API](https://www.rocketlaunch.live/api) and displays it. 

I started this project to learn some Next.JS and Tailwind CSS.

~When finished will be deployed somewhere... (if finished, right now only few things are implemented)~

Certainly not finished, but deployed anyway on [rockets.zttw.it](https://rockets.zttw.it)

## Configuration

Data is fetched through the [Rockets API](https://api.rockets.zttw.it/docs), a thin abstraction over rocketlaunch.live's API. Copy `.env.example` to `.env` and set:

- `API_URL` – base URL of the Rockets API (defaults to `https://api.rockets.zttw.it`; change it if you self-host)
- `API_KEY` – your rocketlaunch.live API key (passed through by the Rockets API)
