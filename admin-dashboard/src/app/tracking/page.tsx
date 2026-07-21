"use client";

import { useEffect, useState } from "react";
import { MapPin, Navigation, Clock, AlertTriangle, Car, Loader2 } from "lucide-react";
import { trackingAPI } from "@/lib/api";

interface Vehicle {
  plate: string;
  driver: string;
  status: "moving" | "idle";
  speed: number;
  lat: number;
  lng: number;
  lastUpdate: string;
  trip: string;
}

function formatTimestamp(ts?: string): string {
  if (!ts) return "N/A";
  const diff = Date.now() - new Date(ts).getTime();
  const mins = Math.floor(diff / 60000);
  if (mins < 1) return "just now";
  if (mins < 60) return `${mins} min ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `${hrs}h ago`;
  return `${Math.floor(hrs / 24)}d ago`;
}

function mapLiveVehicle(v: any): Vehicle {
  return {
    plate: v.vehicle?.plate_number || v.vehicle?.plate || "Unknown",
    driver: v.vehicle?.driver_name || v.driver?.full_name || v.trip?.driver_name || "Unassigned",
    status: (v.speed && v.speed > 0) ? "moving" : "idle",
    speed: v.speed ?? 0,
    lat: v.latitude ?? 0,
    lng: v.longitude ?? 0,
    lastUpdate: formatTimestamp(v.timestamp),
    trip: v.trip?.route || "N/A",
  };
}

export default function TrackingPage() {
  const [vehicles, setVehicles] = useState<Vehicle[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    async function fetchData() {
      try {
        const [liveRes, gpsRes] = await Promise.all([
          trackingAPI.getLiveVehicles(),
          trackingAPI.getGPSData(),
        ]);

        const liveData: Vehicle[] = (Array.isArray(liveRes.data) ? liveRes.data : []).map(mapLiveVehicle);

        const gpsResults = gpsRes.data?.results || [];
        const gpsData: Vehicle[] = gpsResults.map(mapLiveVehicle);

        const seen = new Set<string>();
        const merged: Vehicle[] = [];
        for (const v of [...liveData, ...gpsData]) {
          if (!seen.has(v.plate)) {
            seen.add(v.plate);
            merged.push(v);
          }
        }

        setVehicles(merged.length > 0 ? merged : liveData.length > 0 ? liveData : gpsData);
      } catch (err: any) {
        setError(err?.response?.data?.detail || err?.message || "Failed to load tracking data");
      } finally {
        setLoading(false);
      }
    }
    fetchData();
  }, []);

  const moving = vehicles.filter((v) => v.status === "moving").length;
  const idle = vehicles.filter((v) => v.status === "idle").length;

  if (loading) {
    return (
      <div className="flex items-center justify-center h-[600px]">
        <Loader2 className="w-8 h-8 text-blue-500 animate-spin" />
        <span className="ml-3 text-slate-500 font-medium">Loading fleet data...</span>
      </div>
    );
  }

  if (error) {
    return (
      <div className="flex flex-col items-center justify-center h-[600px] text-center">
        <AlertTriangle className="w-12 h-12 text-red-400 mb-3" />
        <p className="text-lg font-semibold text-slate-700">Failed to load tracking data</p>
        <p className="text-sm text-slate-500 mt-1">{error}</p>
      </div>
    );
  }

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Fleet Tracking</h1>
          <p className="text-sm text-slate-500 mt-1">{vehicles.length} vehicles • {moving} moving • {idle} idle</p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        {/* Map Placeholder */}
        <div className="lg:col-span-2 bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden" style={{ height: "600px" }}>
          <div className="h-full bg-gradient-to-br from-slate-100 to-slate-200 flex items-center justify-center relative">
            <div className="text-center">
              <MapPin className="w-16 h-16 text-blue-300 mx-auto mb-4" />
              <p className="text-lg font-semibold text-slate-500">Fleet Map View</p>
              <p className="text-sm text-slate-400 mt-1">Integrate Google Maps SDK for live tracking</p>
            </div>
            {vehicles.map((v, i) => (
              <div
                key={v.plate}
                className={`absolute w-8 h-8 rounded-full flex items-center justify-center text-white text-xs font-bold shadow-lg cursor-pointer transition-transform hover:scale-110 ${
                  v.status === "moving" ? "bg-emerald-500" : "bg-amber-500"
                }`}
                style={{
                  left: `${20 + (i % 5) * 15}%`,
                  top: `${25 + (i % 3) * 20}%`,
                }}
                title={`${v.plate} - ${v.driver}`}
              >
                <Car className="w-4 h-4" />
              </div>
            ))}
          </div>
        </div>

        {/* Vehicle List */}
        <div className="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden" style={{ height: "600px" }}>
          <div className="p-4 border-b border-slate-100">
            <h2 className="font-semibold text-slate-900">Live Vehicles</h2>
          </div>
          <div className="overflow-y-auto" style={{ height: "calc(600px - 57px)" }}>
            {vehicles.map((v) => (
              <div key={v.plate} className="p-4 border-b border-slate-50 hover:bg-slate-50/50 transition-colors cursor-pointer">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className={`w-10 h-10 rounded-xl flex items-center justify-center ${
                      v.status === "moving" ? "bg-emerald-50" : "bg-amber-50"
                    }`}>
                      <Car className={`w-5 h-5 ${v.status === "moving" ? "text-emerald-600" : "text-amber-600"}`} />
                    </div>
                    <div>
                      <p className="text-sm font-semibold text-slate-800 font-mono">{v.plate}</p>
                      <p className="text-xs text-slate-500">{v.driver}</p>
                    </div>
                  </div>
                  <div className="text-right">
                    <p className={`text-sm font-bold ${v.status === "moving" ? "text-emerald-600" : "text-slate-400"}`}>
                      {v.speed} km/h
                    </p>
                    <span className={`inline-flex items-center px-2 py-0.5 text-[10px] font-bold rounded ${
                      v.status === "moving" ? "bg-emerald-100 text-emerald-700" : "bg-amber-100 text-amber-700"
                    }`}>
                      {v.status.toUpperCase()}
                    </span>
                  </div>
                </div>
                <p className="text-xs text-slate-400 mt-2 ml-[52px]">{v.trip}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
