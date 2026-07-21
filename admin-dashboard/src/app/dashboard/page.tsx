"use client";

import { useState, useEffect } from "react";
import { useRouter } from "next/navigation";
import { Car, Users, Route, Fuel, TrendingUp, TrendingDown, AlertTriangle, Clock, Wrench, MapPin, Activity, Zap, Loader2 } from "lucide-react";
import {
  vehiclesAPI,
  driversAPI,
  tripsAPI,
  fuelAPI,
  maintenanceAPI,
  trackingAPI,
  notificationsAPI,
  aiAPI,
} from "@/lib/api";

function formatTimeAgo(dateStr: string) {
  const diff = Date.now() - new Date(dateStr).getTime();
  const mins = Math.floor(diff / 60000);
  if (mins < 1) return "Just now";
  if (mins < 60) return `${mins}m ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `${hrs}h ago`;
  return `${Math.floor(hrs / 24)}d ago`;
}

const notificationColorMap: Record<string, string> = {
  trip: "blue",
  fuel: "orange",
  maintenance: "red",
  alert: "red",
  info: "green",
  default: "blue",
};
const notificationIconMap: Record<string, any> = {
  trip: Route,
  fuel: Fuel,
  maintenance: Wrench,
  alert: AlertTriangle,
  info: Activity,
};

export default function DashboardPage() {
  const router = useRouter();
  const [loading, setLoading] = useState(true);
  const [vehicleStats, setVehicleStats] = useState<any>(null);
  const [driverStats, setDriverStats] = useState<any>(null);
  const [tripStats, setTripStats] = useState<any>(null);
  const [fuelStats, setFuelStats] = useState<any>(null);
  const [liveVehicles, setLiveVehicles] = useState<any[]>([]);
  const [notifications, setNotifications] = useState<any[]>([]);
  const [insights, setInsights] = useState<any[]>([]);
  const [maintenanceRequests, setMaintenanceRequests] = useState<any[]>([]);
  const [lastUpdated, setLastUpdated] = useState(new Date().toLocaleTimeString());

  useEffect(() => {
    async function fetchAll() {
      try {
        const [
          vsRes, dsRes, tsRes, fsRes, lvRes, notifRes, insRes, mrRes,
        ] = await Promise.allSettled([
          vehiclesAPI.getStats(),
          driversAPI.getStats(),
          tripsAPI.getStats(),
          fuelAPI.getStats(),
          trackingAPI.getLiveVehicles(),
          notificationsAPI.list(),
          aiAPI.listInsights({ page_size: 4 }),
          maintenanceAPI.listRequests({ status: "pending", page_size: 5 }),
        ]);

        if (vsRes.status === "fulfilled") setVehicleStats(vsRes.value.data);
        if (dsRes.status === "fulfilled") setDriverStats(dsRes.value.data);
        if (tsRes.status === "fulfilled") setTripStats(tsRes.value.data);
        if (fsRes.status === "fulfilled") setFuelStats(fsRes.value.data);
        if (lvRes.status === "fulfilled") {
          const d = lvRes.value.data;
          setLiveVehicles(Array.isArray(d) ? d : d?.results ?? []);
        }
        if (notifRes.status === "fulfilled") {
          const d = notifRes.value.data;
          setNotifications(Array.isArray(d) ? d : d?.results ?? []);
        }
        if (insRes.status === "fulfilled") {
          const d = insRes.value.data;
          setInsights(Array.isArray(d) ? d : d?.results ?? []);
        }
        if (mrRes.status === "fulfilled") {
          const d = mrRes.value.data;
          setMaintenanceRequests(Array.isArray(d) ? d : d?.results ?? []);
        }
      } catch {
        // graceful
      } finally {
        setLoading(false);
        setLastUpdated(new Date().toLocaleTimeString());
      }
    }
    fetchAll();
  }, []);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-[60vh]">
        <div className="flex flex-col items-center gap-3">
          <Loader2 className="w-8 h-8 text-blue-500 animate-spin" />
          <p className="text-sm text-slate-500 font-medium">Loading dashboard...</p>
        </div>
      </div>
    );
  }

  const totalVehicles = vehicleStats?.total_vehicles ?? vehicleStats?.total ?? vehicleStats?.count ?? 0;
  const activeDrivers = driverStats?.active_drivers ?? driverStats?.active ?? driverStats?.count ?? 0;
  const activeTrips = tripStats?.active_trips ?? tripStats?.active ?? tripStats?.in_progress ?? 0;
  const pendingApprovals =
    tripStats?.pending_approvals ??
    tripStats?.pending ??
    maintenanceRequests.filter((r: any) => r.status === "pending").length;

  const fuelConsumed = fuelStats?.total_fuel_consumed ?? fuelStats?.total_consumed ?? fuelStats?.total ?? null;
  const maintenancePending =
    vehicleStats?.in_maintenance ??
    maintenanceRequests.length;
  const liveCount = liveVehicles.length;

  const vehicleStatusActive = vehicleStats?.active_vehicles ?? vehicleStats?.active ?? 0;
  const vehicleStatusMaintenance = vehicleStats?.in_maintenance ?? vehicleStats?.maintenance ?? 0;
  const vehicleStatusInactive = vehicleStats?.inactive_vehicles ?? vehicleStats?.inactive ?? 0;

  const fuelTrend = fuelStats?.trend ?? fuelStats?.weekly_change ?? null;
  const fuelTrendPositive = fuelTrend !== null && fuelTrend < 0;

  const dailyFuelData = fuelStats?.daily_consumption ?? fuelStats?.daily ?? null;

  const activityItems = notifications.slice(0, 5).map((n: any) => ({
    icon: notificationIconMap[n.category] ?? notificationIconMap[n.type] ?? Activity,
    title: n.title ?? n.message ?? "Notification",
    description: n.body ?? n.description ?? n.message ?? "",
    time: n.created_at ? formatTimeAgo(n.created_at) : n.time ?? "",
    color: notificationColorMap[n.category] ?? notificationColorMap[n.type] ?? notificationColorMap.default,
  }));

  const insightItems = insights.slice(0, 4).map((ins: any) => ({
    title: ins.title ?? ins.name ?? "Insight",
    description: ins.description ?? ins.message ?? ins.detail ?? "",
    severity: (ins.severity ?? ins.priority ?? "info") as "info" | "warning" | "critical",
  }));

  const utilizationPct = totalVehicles > 0 ? Math.round((vehicleStatusActive / totalVehicles) * 100) : 0;

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Dashboard</h1>
          <p className="text-sm text-slate-500 mt-1">Welcome back. Here&apos;s your fleet overview.</p>
        </div>
        <div className="flex items-center gap-2">
          <span className="text-xs text-slate-400 bg-slate-100 px-3 py-1.5 rounded-lg font-medium">
            Last updated: {lastUpdated}
          </span>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-5">
        <StatCard title="Total Vehicles" value={String(totalVehicles)} change={vehicleStats?.new_this_month ? `+${vehicleStats.new_this_month} this month` : "—"} isPositive={true} icon={Car} color="blue" />
        <StatCard title="Active Drivers" value={String(activeDrivers)} change={driverStats?.new_this_week ? `+${driverStats.new_this_week} this week` : "—"} isPositive={true} icon={Users} color="green" />
        <StatCard title="Active Trips" value={String(activeTrips)} change={tripStats?.new_today ? `+${tripStats.new_today} today` : "—"} isPositive={true} icon={Route} color="orange" />
        <StatCard title="Pending Approvals" value={String(pendingApprovals)} change={tripStats?.pending_change ? tripStats.pending_change : "—"} isPositive={false} icon={AlertTriangle} color="red" />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
        <MiniStatCard icon={Fuel} label="Fuel Consumed" value={fuelConsumed !== null ? `${Number(fuelConsumed).toLocaleString()} L` : "—"} sublabel="This month" color="purple" />
        <MiniStatCard icon={Wrench} label="Maintenance" value={`${maintenancePending} pending`} sublabel={vehicleStats?.urgent_maintenance ? `${vehicleStats.urgent_maintenance} urgent` : ""} color="orange" />
        <MiniStatCard icon={MapPin} label="Live Tracking" value={`${liveCount} active`} sublabel={liveCount > 0 ? "" : "No vehicles online"} color="green" />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        <div className="lg:col-span-2 bg-white rounded-2xl border border-slate-100 p-6 shadow-sm">
          <div className="flex items-center justify-between mb-6">
            <div>
              <h2 className="text-lg font-semibold text-slate-900">Fuel Consumption</h2>
              <p className="text-sm text-slate-500">Last 7 days</p>
            </div>
            {fuelTrend !== null && (
              <div className={`flex items-center gap-1.5 text-sm px-3 py-1.5 rounded-lg font-medium ${fuelTrendPositive ? "text-emerald-600 bg-emerald-50" : "text-red-600 bg-red-50"}`}>
                {fuelTrendPositive ? <TrendingUp className="w-4 h-4" /> : <TrendingDown className="w-4 h-4" />}
                <span>{fuelTrendPositive ? "" : "+"}{fuelTrend}% vs last week</span>
              </div>
            )}
          </div>
          <div className="h-56 flex items-end gap-3">
            {dailyFuelData && dailyFuelData.length > 0 ? (
              dailyFuelData.slice(0, 7).map((value: number, i: number) => {
                const maxVal = Math.max(...dailyFuelData.slice(0, 7), 1);
                return (
                  <div key={i} className="flex-1 flex flex-col items-center gap-2">
                    <div className="w-full relative group">
                      <div className={`w-full rounded-lg transition-all duration-300 hover:opacity-80 cursor-pointer ${i === 2 ? "bg-blue-500" : "bg-blue-200"}`} style={{ height: `${(value / maxVal) * 160}px` }} />
                      <div className="absolute -top-8 left-1/2 -translate-x-1/2 bg-slate-800 text-white text-xs px-2 py-1 rounded opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap">{value}L</div>
                    </div>
                    <span className="text-xs text-slate-400 font-medium">{["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][i]}</span>
                  </div>
                );
              })
            ) : (
              <div className="w-full h-full flex items-center justify-center text-sm text-slate-400">No data available</div>
            )}
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm">
          <h2 className="text-lg font-semibold text-slate-900 mb-6">Vehicle Status</h2>
          <div className="space-y-5">
            <StatusItem label="Active" count={vehicleStatusActive} total={totalVehicles || 1} color="emerald" />
            <StatusItem label="In Maintenance" count={vehicleStatusMaintenance} total={totalVehicles || 1} color="amber" />
            <StatusItem label="Inactive" count={vehicleStatusInactive} total={totalVehicles || 1} color="slate" />
          </div>
          <div className="mt-6 pt-5 border-t border-slate-100">
            <div className="text-center">
              <span className="text-3xl font-bold text-slate-900">{utilizationPct}%</span>
              <p className="text-sm text-slate-500 mt-1">Fleet Utilization</p>
            </div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm">
          <div className="flex items-center justify-between mb-5">
            <h2 className="text-lg font-semibold text-slate-900">Recent Activity</h2>
            <button onClick={() => router.push("/notifications")} className="text-sm text-blue-600 hover:text-blue-700 font-medium">View all</button>
          </div>
          <div className="space-y-4">
            {activityItems.length > 0 ? (
              activityItems.map((item: any, i: number) => (
                <ActivityItem key={i} icon={item.icon} title={item.title} description={item.description} time={item.time} color={item.color} />
              ))
            ) : (
              <p className="text-sm text-slate-400 text-center py-8">No recent activity</p>
            )}
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm">
          <div className="flex items-center justify-between mb-5">
            <div className="flex items-center gap-2">
              <h2 className="text-lg font-semibold text-slate-900">AI Insights</h2>
              <span className="flex items-center gap-1 text-xs font-semibold bg-gradient-to-r from-violet-500 to-purple-500 text-white px-2 py-0.5 rounded-full">
                <Zap className="w-3 h-3" /> AI
              </span>
            </div>
            <button onClick={() => router.push("/reports")} className="text-sm text-blue-600 hover:text-blue-700 font-medium">View all</button>
          </div>
          <div className="space-y-3">
            {insightItems.length > 0 ? (
              insightItems.map((item: any, i: number) => (
                <InsightCard key={i} title={item.title} description={item.description} severity={item.severity} />
              ))
            ) : (
              <p className="text-sm text-slate-400 text-center py-8">No AI insights available</p>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

function StatCard({ title, value, change, isPositive, icon: Icon, color }: { title: string; value: string; change: string; isPositive: boolean; icon: any; color: string }) {
  const colorConfig: Record<string, { bg: string; icon: string; ring: string }> = {
    blue: { bg: "bg-blue-50", icon: "text-blue-600", ring: "ring-blue-500/10" },
    green: { bg: "bg-emerald-50", icon: "text-emerald-600", ring: "ring-emerald-500/10" },
    orange: { bg: "bg-amber-50", icon: "text-amber-600", ring: "ring-amber-500/10" },
    red: { bg: "bg-red-50", icon: "text-red-600", ring: "ring-red-500/10" },
    purple: { bg: "bg-purple-50", icon: "text-purple-600", ring: "ring-purple-500/10" },
  };
  const c = colorConfig[color] || colorConfig.blue;

  return (
    <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm hover:shadow-md transition-shadow">
      <div className="flex items-center justify-between">
        <div className={`p-3 rounded-xl ${c.bg} ring-1 ${c.ring}`}>
          <Icon className={`w-5 h-5 ${c.icon}`} />
        </div>
        <div className={`flex items-center gap-1 text-xs font-semibold px-2 py-1 rounded-lg ${isPositive ? "text-emerald-700 bg-emerald-50" : "text-red-700 bg-red-50"}`}>
          {isPositive ? <TrendingUp className="w-3.5 h-3.5" /> : <TrendingDown className="w-3.5 h-3.5" />}
          {change}
        </div>
      </div>
      <p className="mt-4 text-3xl font-bold text-slate-900 tracking-tight">{value}</p>
      <p className="text-sm text-slate-500 mt-0.5">{title}</p>
    </div>
  );
}

function MiniStatCard({ icon: Icon, label, value, sublabel, color }: { icon: any; label: string; value: string; sublabel: string; color: string }) {
  const colorConfig: Record<string, string> = {
    purple: "from-purple-500 to-violet-600",
    orange: "from-amber-500 to-orange-600",
    green: "from-emerald-500 to-green-600",
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm">
      <div className="flex items-center gap-4">
        <div className={`w-12 h-12 rounded-xl bg-gradient-to-br ${colorConfig[color]} flex items-center justify-center shadow-lg`}>
          <Icon className="w-6 h-6 text-white" />
        </div>
        <div>
          <p className="text-xs text-slate-500 font-medium">{label}</p>
          <p className="text-xl font-bold text-slate-900">{value}</p>
          <p className="text-xs text-slate-400">{sublabel}</p>
        </div>
      </div>
    </div>
  );
}

function StatusItem({ label, count, total, color }: { label: string; count: number; total: number; color: string }) {
  const percentage = total > 0 ? (count / total) * 100 : 0;
  const colorConfig: Record<string, { bar: string; dot: string; text: string }> = {
    emerald: { bar: "bg-emerald-500", dot: "bg-emerald-500", text: "text-emerald-600" },
    amber: { bar: "bg-amber-500", dot: "bg-amber-500", text: "text-amber-600" },
    slate: { bar: "bg-slate-300", dot: "bg-slate-400", text: "text-slate-500" },
  };
  const c = colorConfig[color];

  return (
    <div>
      <div className="flex items-center justify-between mb-2">
        <div className="flex items-center gap-2.5">
          <div className={`w-2.5 h-2.5 rounded-full ${c.dot}`} />
          <span className="text-sm font-medium text-slate-700">{label}</span>
        </div>
        <span className={`text-sm font-bold ${c.text}`}>{count}</span>
      </div>
      <div className="w-full h-2 bg-slate-100 rounded-full overflow-hidden">
        <div className={`h-full ${c.bar} rounded-full transition-all duration-500`} style={{ width: `${percentage}%` }} />
      </div>
    </div>
  );
}

function ActivityItem({ icon: Icon, title, description, time, color }: { icon: any; title: string; description: string; time: string; color: string }) {
  const colorConfig: Record<string, string> = {
    blue: "bg-blue-50 text-blue-600",
    green: "bg-emerald-50 text-emerald-600",
    orange: "bg-amber-50 text-amber-600",
    red: "bg-red-50 text-red-600",
  };

  return (
    <div className="flex items-start gap-3.5 group">
      <div className={`p-2 rounded-xl ${colorConfig[color]} flex-shrink-0`}>
        <Icon className="w-4 h-4" />
      </div>
      <div className="flex-1 min-w-0">
        <p className="text-sm font-semibold text-slate-800">{title}</p>
        <p className="text-sm text-slate-500 truncate">{description}</p>
      </div>
      <span className="text-xs text-slate-400 whitespace-nowrap mt-0.5">{time}</span>
    </div>
  );
}

function InsightCard({ title, description, severity }: { title: string; description: string; severity: "info" | "warning" | "critical" }) {
  const severityConfig: Record<string, { bg: string; border: string; icon: string; title: string }> = {
    info: { bg: "bg-blue-50/50", border: "border-blue-200/50", icon: "text-blue-500", title: "text-blue-800" },
    warning: { bg: "bg-amber-50/50", border: "border-amber-200/50", icon: "text-amber-500", title: "text-amber-800" },
    critical: { bg: "bg-red-50/50", border: "border-red-200/50", icon: "text-red-500", title: "text-red-800" },
  };
  const c = severityConfig[severity] ?? severityConfig.info;

  return (
    <div className={`p-4 rounded-xl border ${c.bg} ${c.border} hover:shadow-sm transition-shadow`}>
      <div className="flex items-start gap-3">
        <div className={`mt-0.5 ${c.icon}`}>
          {severity === "critical" ? <AlertTriangle className="w-4 h-4" /> :
           severity === "warning" ? <Clock className="w-4 h-4" /> :
           <Activity className="w-4 h-4" />}
        </div>
        <div className="flex-1 min-w-0">
          <h3 className={`text-sm font-semibold ${c.title}`}>{title}</h3>
          <p className="text-sm text-slate-600 mt-1 leading-relaxed">{description}</p>
        </div>
      </div>
    </div>
  );
}
