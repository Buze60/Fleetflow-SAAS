"use client";

import { useState, useEffect, useCallback, useMemo } from "react";
import { Bell, Check, CheckCheck, Fuel, Wrench, Route, AlertTriangle, Shield, MapPin, Loader2, Search, X } from "lucide-react";
import { notificationsAPI } from "@/lib/api";
import { useToast } from "@/components/ui/toast";

function timeAgo(dateStr: string): string {
  const now = Date.now();
  const then = new Date(dateStr).getTime();
  const seconds = Math.floor((now - then) / 1000);
  if (seconds < 60) return `${seconds} sec ago`;
  const minutes = Math.floor(seconds / 60);
  if (minutes < 60) return `${minutes} min ago`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `${hours} hour${hours > 1 ? "s" : ""} ago`;
  const days = Math.floor(hours / 24);
  return `${days} day${days > 1 ? "s" : ""} ago`;
}

const TYPE_FILTERS = [
  { key: "all", label: "All" },
  { key: "trip", label: "Trip" },
  { key: "fuel", label: "Fuel" },
  { key: "maintenance", label: "Maintenance" },
  { key: "alert", label: "Alert" },
  { key: "info", label: "Info" },
];

const TYPE_ICON_MAP: Record<string, string[]> = {
  trip: ["trip_approval"],
  fuel: ["fuel_approval"],
  maintenance: ["maintenance_due", "insurance_expiry", "license_expiry", "inspection_due"],
  alert: ["violation", "geofence_alert"],
  info: ["system"],
};

function matchesFilter(type: string, filter: string): boolean {
  if (filter === "all") return true;
  return TYPE_ICON_MAP[filter]?.includes(type) ?? false;
}

const TYPE_ICONS: Record<string, any> = {
  fuel_approval: Fuel,
  maintenance_due: Wrench,
  trip_approval: Route,
  inspection_due: Shield,
  geofence_alert: MapPin,
  insurance_expiry: AlertTriangle,
  license_expiry: AlertTriangle,
  violation: AlertTriangle,
  system: Bell,
};

const PRIORITY_COLORS: Record<string, string> = {
  urgent: "bg-red-50 text-red-600 border-red-200",
  high: "bg-orange-50 text-orange-600 border-orange-200",
  medium: "bg-blue-50 text-blue-600 border-blue-200",
  low: "bg-slate-50 text-slate-500 border-slate-200",
};

export default function NotificationsPage() {
  const { toast } = useToast();
  const [notifications, setNotifications] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [markingAll, setMarkingAll] = useState(false);
  const [markingId, setMarkingId] = useState<string | null>(null);
  const [activeFilter, setActiveFilter] = useState("all");
  const [search, setSearch] = useState("");

  const fetchNotifications = useCallback(async () => {
    try {
      const res = await notificationsAPI.list();
      setNotifications(res.data.results ?? res.data);
      setError(null);
    } catch {
      setError("Failed to load notifications. Please try again.");
      toast("error", "Could not load notifications");
    } finally {
      setLoading(false);
    }
  }, [toast]);

  useEffect(() => { fetchNotifications(); }, [fetchNotifications]);

  const unreadCount = notifications.filter((n) => !n.is_read).length;

  const filtered = useMemo(() => {
    let list = notifications;
    if (activeFilter !== "all") {
      list = list.filter((n) => matchesFilter(n.notification_type, activeFilter));
    }
    if (search.trim()) {
      const q = search.toLowerCase();
      list = list.filter(
        (n) =>
          n.title?.toLowerCase().includes(q) ||
          n.message?.toLowerCase().includes(q)
      );
    }
    return list;
  }, [notifications, activeFilter, search]);

  const handleMarkAllRead = async () => {
    setMarkingAll(true);
    try {
      await notificationsAPI.markAllRead();
      await fetchNotifications();
      toast("success", "All notifications marked as read");
    } catch {
      toast("error", "Failed to mark all as read");
    } finally {
      setMarkingAll(false);
    }
  };

  const handleMarkRead = async (id: string) => {
    setMarkingId(id);
    try {
      await notificationsAPI.markRead(id);
      setNotifications((prev) =>
        prev.map((n) => (n.id === id ? { ...n, is_read: true, read_at: new Date().toISOString() } : n))
      );
      toast("success", "Notification marked as read");
    } catch {
      toast("error", "Failed to mark as read");
    } finally {
      setMarkingId(null);
    }
  };

  return (
    <div className="space-y-6 animate-fade-in">
      {error && (
        <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-xl text-sm flex items-center justify-between">
          <span>{error}</span>
          <button onClick={() => setError(null)} className="text-red-500 hover:text-red-700">
            <X className="w-4 h-4" />
          </button>
        </div>
      )}

      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Notifications</h1>
          <p className="text-sm text-slate-500 mt-1">
            {unreadCount > 0 ? (
              <span className="inline-flex items-center gap-1.5">
                <span className="inline-flex items-center justify-center w-5 h-5 text-xs font-bold text-white bg-blue-600 rounded-full">
                  {unreadCount}
                </span>
                unread notification{unreadCount !== 1 && "s"}
              </span>
            ) : (
              "All caught up"
            )}
          </p>
        </div>
        <button
          onClick={handleMarkAllRead}
          disabled={markingAll || unreadCount === 0}
          className="flex items-center gap-2 px-4 py-2.5 text-sm font-medium text-blue-600 bg-blue-50 rounded-xl hover:bg-blue-100 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
        >
          {markingAll ? <Loader2 className="w-4 h-4 animate-spin" /> : <CheckCheck className="w-4 h-4" />}
          Mark all read
        </button>
      </div>

      <div className="flex flex-col sm:flex-row gap-3">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
          <input
            type="text"
            placeholder="Search notifications..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-10 pr-4 py-2.5 bg-white border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 transition-all"
          />
          {search && (
            <button onClick={() => setSearch("")} className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600">
              <X className="w-4 h-4" />
            </button>
          )}
        </div>
        <div className="flex gap-1 bg-slate-100 rounded-xl p-1">
          {TYPE_FILTERS.map((f) => (
            <button
              key={f.key}
              onClick={() => setActiveFilter(f.key)}
              className={`px-3 py-1.5 text-xs font-medium rounded-lg transition-colors ${
                activeFilter === f.key
                  ? "bg-white text-slate-900 shadow-sm"
                  : "text-slate-500 hover:text-slate-700"
              }`}
            >
              {f.label}
            </button>
          ))}
        </div>
      </div>

      {loading ? (
        <div className="flex items-center justify-center py-20">
          <Loader2 className="w-8 h-8 text-blue-500 animate-spin" />
        </div>
      ) : filtered.length === 0 ? (
        <div className="text-center py-20">
          <Bell className="w-10 h-10 text-slate-300 mx-auto mb-3" />
          <p className="text-sm text-slate-500">
            {notifications.length === 0 ? "No notifications yet" : "No notifications match your filters"}
          </p>
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.map((notif) => {
            const IconComp = TYPE_ICONS[notif.notification_type] || Bell;
            const priority = notif.priority || "low";
            return (
              <div key={notif.id} className={`bg-white rounded-2xl border p-5 shadow-sm hover:shadow-md transition-all ${
                notif.is_read ? "border-slate-100" : "border-blue-100 bg-blue-50/20"
              }`}>
                <div className="flex items-start gap-4">
                  <div className={`p-2.5 rounded-xl border ${PRIORITY_COLORS[priority] || PRIORITY_COLORS.low}`}>
                    <IconComp className="w-5 h-5" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-2">
                      <h3 className={`text-sm font-semibold ${notif.is_read ? "text-slate-700" : "text-slate-900"}`}>
                        {notif.title}
                      </h3>
                      {!notif.is_read && (
                        <span className="w-2 h-2 bg-blue-500 rounded-full flex-shrink-0" />
                      )}
                    </div>
                    <p className="text-sm text-slate-500 mt-1 leading-relaxed">{notif.message}</p>
                    <p className="text-xs text-slate-400 mt-2">{timeAgo(notif.created_at ?? notif.time)}</p>
                  </div>
                  {!notif.is_read && (
                    <button
                      onClick={() => handleMarkRead(notif.id)}
                      disabled={markingId === notif.id}
                      className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors disabled:opacity-50"
                    >
                      {markingId === notif.id ? <Loader2 className="w-4 h-4 animate-spin" /> : <Check className="w-4 h-4" />}
                    </button>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
