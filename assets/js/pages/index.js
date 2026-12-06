import { getSession } from "../core/auth-guard.js";

const session = await getSession();
window.location.replace(session ? "/dashboard.html" : "/login.html");
