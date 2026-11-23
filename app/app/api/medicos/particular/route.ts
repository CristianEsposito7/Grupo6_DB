import { hospital } from "@/lib/server/hospital";
import {responder} from "@/lib/server/http";

export async function GET(request: Request){
    const params = new URL(request.url).searchParams;
    return responder(()=> hospital.medico(params.get("matricula")));
    
}