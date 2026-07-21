"use client";

import { useState, useEffect, useRef } from "react";
import { Building2, CreditCard, Settings2, KeyRound, Save, Loader2, Upload, Eye, EyeOff } from "lucide-react";
import { companyAPI, authAPI } from "@/lib/api";
import { useToast } from "@/components/ui/toast";

const TABS = [
  { id: "profile", label: "Company Profile", icon: Building2 },
  { id: "subscription", label: "Subscription", icon: CreditCard },
  { id: "operations", label: "Operations", icon: Settings2 },
  { id: "account", label: "Account", icon: KeyRound },
];

const CURRENCIES = ["ETB", "USD", "EUR", "KES", "NGN"];
const TIMEZONES = ["Africa/Addis_Ababa", "Africa/Nairobi", "Africa/Lagos", "Africa/Johannesburg", "UTC"];

export default function SettingsPage() {
  const { toast } = useToast();
  const [activeTab, setActiveTab] = useState("profile");
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [companyId, setCompanyId] = useState<string | null>(null);

  const [companyName, setCompanyName] = useState("");
  const [companyEmail, setCompanyEmail] = useState("");
  const [companyPhone, setCompanyPhone] = useState("");
  const [companyAddress, setCompanyAddress] = useState("");
  const [companyCity, setCompanyCity] = useState("");
  const [companyCountry, setCompanyCountry] = useState("");
  const [primaryColor, setPrimaryColor] = useState("#3b82f6");
  const [secondaryColor, setSecondaryColor] = useState("#1e40af");
  const [currency, setCurrency] = useState("ETB");
  const [timezone, setTimezone] = useState("Africa/Addis_Ababa");
  const [maxVehicles, setMaxVehicles] = useState("50");
  const [logo, setLogo] = useState<string | null>(null);
  const logoRef = useRef<HTMLInputElement>(null);

  const [subscriptionPlan, setSubscriptionPlan] = useState("");
  const [subscriptionStart, setSubscriptionStart] = useState("");
  const [subscriptionEnd, setSubscriptionEnd] = useState("");
  const [isActive, setIsActive] = useState(false);

  const [fuelApproval, setFuelApproval] = useState(false);
  const [maintenanceApproval, setMaintenanceApproval] = useState(false);
  const [tripApproval, setTripApproval] = useState(false);
  const [gpsTracking, setGpsTracking] = useState(false);
  const [geofencing, setGeofencing] = useState(false);
  const [maintIntervalKm, setMaintIntervalKm] = useState("10000");
  const [maintIntervalDays, setMaintIntervalDays] = useState("90");

  const [oldPassword, setOldPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showOld, setShowOld] = useState(false);
  const [showNew, setShowNew] = useState(false);
  const [changingPassword, setChangingPassword] = useState(false);

  useEffect(() => {
    async function fetchData() {
      try {
        const [companyRes, settingsRes] = await Promise.allSettled([
          companyAPI.get(),
          companyAPI.getSettings(),
        ]);

        if (companyRes.status === "fulfilled") {
          const d = companyRes.value.data;
          const company = Array.isArray(d?.results) ? d.results[0] : d;
          if (company) {
            setCompanyId(company.id);
            setCompanyName(company.name || "");
            setCompanyEmail(company.email || "");
            setCompanyPhone(company.phone || "");
            setCompanyAddress(company.address || "");
            setCompanyCity(company.city || "");
            setCompanyCountry(company.country || "");
            setPrimaryColor(company.primary_color || "#3b82f6");
            setSecondaryColor(company.secondary_color || "#1e40af");
            setCurrency(company.currency || "ETB");
            setTimezone(company.timezone || "Africa/Addis_Ababa");
            setMaxVehicles(String(company.max_vehicles ?? 50));
            setLogo(company.logo || null);
            setSubscriptionPlan(company.subscription_plan || "basic");
            setSubscriptionStart(company.subscription_start || "");
            setSubscriptionEnd(company.subscription_end || "");
            setIsActive(company.is_active ?? false);
          }
        }

        if (settingsRes.status === "fulfilled") {
          const s = settingsRes.value.data;
          setFuelApproval(s.fuel_approval_required ?? false);
          setMaintenanceApproval(s.maintenance_approval_required ?? false);
          setTripApproval(s.trip_approval_required ?? false);
          setGpsTracking(s.gps_tracking_enabled ?? false);
          setGeofencing(s.geofencing_enabled ?? false);
          setMaintIntervalKm(String(s.preventive_maintenance_interval_km ?? 10000));
          setMaintIntervalDays(String(s.preventive_maintenance_interval_days ?? 90));
        }
      } catch {
        toast("error", "Failed to load settings");
      } finally {
        setLoading(false);
      }
    }
    fetchData();
  }, []);

  async function handleSaveProfile() {
    if (!companyId) return;
    setSaving(true);
    try {
      const payload: any = {
        name: companyName,
        email: companyEmail,
        phone: companyPhone,
        address: companyAddress,
        city: companyCity,
        country: companyCountry,
        primary_color: primaryColor,
        secondary_color: secondaryColor,
        currency,
        timezone,
        max_vehicles: Number(maxVehicles),
      };
      await companyAPI.update(companyId, payload);
      toast("success", "Company profile updated successfully");
    } catch {
      toast("error", "Failed to update company profile");
    } finally {
      setSaving(false);
    }
  }

  async function handleSaveOperations() {
    setSaving(true);
    try {
      await companyAPI.updateSettings({
        fuel_approval_required: fuelApproval,
        maintenance_approval_required: maintenanceApproval,
        trip_approval_required: tripApproval,
        gps_tracking_enabled: gpsTracking,
        geofencing_enabled: geofencing,
        preventive_maintenance_interval_km: Number(maintIntervalKm),
        preventive_maintenance_interval_days: Number(maintIntervalDays),
      });
      toast("success", "Operations settings updated successfully");
    } catch {
      toast("error", "Failed to update operations settings");
    } finally {
      setSaving(false);
    }
  }

  async function handleChangePassword() {
    if (newPassword !== confirmPassword) {
      toast("error", "New passwords do not match");
      return;
    }
    if (newPassword.length < 8) {
      toast("error", "New password must be at least 8 characters");
      return;
    }
    setChangingPassword(true);
    try {
      await authAPI.changePassword({ old_password: oldPassword, new_password: newPassword });
      toast("success", "Password changed successfully");
      setOldPassword("");
      setNewPassword("");
      setConfirmPassword("");
    } catch {
      toast("error", "Failed to change password. Check your current password.");
    } finally {
      setChangingPassword(false);
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-[60vh]">
        <div className="flex flex-col items-center gap-3">
          <Loader2 className="w-8 h-8 text-blue-500 animate-spin" />
          <p className="text-sm text-slate-500 font-medium">Loading settings...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-6 animate-fade-in max-w-4xl">
      <div>
        <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Settings</h1>
        <p className="text-sm text-slate-500 mt-1">Manage your company and system preferences</p>
      </div>

      <div className="flex gap-1 bg-slate-100 p-1 rounded-xl">
        {TABS.map((tab) => (
          <button
            key={tab.id}
            onClick={() => setActiveTab(tab.id)}
            className={`flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-medium transition-all ${
              activeTab === tab.id
                ? "bg-white text-blue-600 shadow-sm"
                : "text-slate-500 hover:text-slate-700 hover:bg-white/50"
            }`}
          >
            <tab.icon className="w-4 h-4" />
            {tab.label}
          </button>
        ))}
      </div>

      {activeTab === "profile" && (
        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm space-y-6">
          <h2 className="text-lg font-semibold text-slate-900">Company Profile</h2>

          <div className="flex items-center gap-6">
            <div
              className="w-20 h-20 rounded-2xl border-2 border-dashed border-slate-200 flex items-center justify-center overflow-hidden cursor-pointer hover:border-blue-400 transition-colors"
              onClick={() => logoRef.current?.click()}
            >
              {logo ? (
                <img src={logo} alt="Logo" className="w-full h-full object-cover" />
              ) : (
                <Upload className="w-6 h-6 text-slate-300" />
              )}
            </div>
            <div>
              <p className="text-sm font-medium text-slate-700">Company Logo</p>
              <p className="text-xs text-slate-400 mt-0.5">Click to upload</p>
              <input
                ref={logoRef}
                type="file"
                accept="image/*"
                className="hidden"
                onChange={(e) => {
                  const file = e.target.files?.[0];
                  if (file) {
                    const reader = new FileReader();
                    reader.onload = (ev) => setLogo(ev.target?.result as string);
                    reader.readAsDataURL(file);
                  }
                }}
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Company Name</label>
              <input
                type="text"
                value={companyName}
                onChange={(e) => setCompanyName(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Email</label>
              <input
                type="email"
                value={companyEmail}
                onChange={(e) => setCompanyEmail(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Phone</label>
              <input
                type="text"
                value={companyPhone}
                onChange={(e) => setCompanyPhone(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">City</label>
              <input
                type="text"
                value={companyCity}
                onChange={(e) => setCompanyCity(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Country</label>
              <input
                type="text"
                value={companyCountry}
                onChange={(e) => setCompanyCountry(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Address</label>
              <input
                type="text"
                value={companyAddress}
                onChange={(e) => setCompanyAddress(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Currency</label>
              <select
                value={currency}
                onChange={(e) => setCurrency(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              >
                {CURRENCIES.map((c) => (
                  <option key={c} value={c}>{c}</option>
                ))}
              </select>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Timezone</label>
              <select
                value={timezone}
                onChange={(e) => setTimezone(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              >
                {TIMEZONES.map((t) => (
                  <option key={t} value={t}>{t}</option>
                ))}
              </select>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Max Vehicles</label>
              <input
                type="number"
                value={maxVehicles}
                onChange={(e) => setMaxVehicles(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Primary Color</label>
              <div className="flex items-center gap-3">
                <input
                  type="color"
                  value={primaryColor}
                  onChange={(e) => setPrimaryColor(e.target.value)}
                  className="w-10 h-10 rounded-lg border border-slate-200 cursor-pointer"
                />
                <input
                  type="text"
                  value={primaryColor}
                  onChange={(e) => setPrimaryColor(e.target.value)}
                  className="flex-1 px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
                />
              </div>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Secondary Color</label>
              <div className="flex items-center gap-3">
                <input
                  type="color"
                  value={secondaryColor}
                  onChange={(e) => setSecondaryColor(e.target.value)}
                  className="w-10 h-10 rounded-lg border border-slate-200 cursor-pointer"
                />
                <input
                  type="text"
                  value={secondaryColor}
                  onChange={(e) => setSecondaryColor(e.target.value)}
                  className="flex-1 px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
                />
              </div>
            </div>
          </div>

          <div className="flex justify-end pt-2">
            <button
              onClick={handleSaveProfile}
              disabled={saving}
              className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white text-sm font-semibold rounded-xl hover:bg-blue-700 transition-colors disabled:opacity-50"
            >
              {saving ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
              Save Profile
            </button>
          </div>
        </div>
      )}

      {activeTab === "subscription" && (
        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm space-y-6">
          <h2 className="text-lg font-semibold text-slate-900">Subscription</h2>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Current Plan</label>
              <div className="px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl">
                <span className={`inline-flex items-center px-3 py-1 rounded-full text-sm font-semibold ${
                  subscriptionPlan === "enterprise"
                    ? "bg-purple-100 text-purple-700"
                    : subscriptionPlan === "standard"
                    ? "bg-blue-100 text-blue-700"
                    : "bg-slate-100 text-slate-700"
                }`}>
                  {subscriptionPlan ? subscriptionPlan.charAt(0).toUpperCase() + subscriptionPlan.slice(1) : "—"}
                </span>
              </div>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Status</label>
              <div className="px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl">
                <span className={`inline-flex items-center gap-1.5 text-sm font-semibold ${
                  isActive ? "text-emerald-700" : "text-red-700"
                }`}>
                  <span className={`w-2 h-2 rounded-full ${isActive ? "bg-emerald-500" : "bg-red-500"}`} />
                  {isActive ? "Active" : "Inactive"}
                </span>
              </div>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Subscription Start</label>
              <div className="px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700">
                {subscriptionStart ? new Date(subscriptionStart).toLocaleDateString() : "—"}
              </div>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Subscription End</label>
              <div className="px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700">
                {subscriptionEnd ? new Date(subscriptionEnd).toLocaleDateString() : "—"}
              </div>
            </div>
          </div>
        </div>
      )}

      {activeTab === "operations" && (
        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm space-y-6">
          <h2 className="text-lg font-semibold text-slate-900">Operations</h2>

          <div className="space-y-1">
            <ToggleRow
              title="Fuel Approval Required"
              description="Require manager approval for fuel requests"
              checked={fuelApproval}
              onChange={setFuelApproval}
            />
            <ToggleRow
              title="Maintenance Approval Required"
              description="Require approval for maintenance requests"
              checked={maintenanceApproval}
              onChange={setMaintenanceApproval}
            />
            <ToggleRow
              title="Trip Approval Required"
              description="Require approval before trips can start"
              checked={tripApproval}
              onChange={setTripApproval}
            />
            <ToggleRow
              title="GPS Tracking"
              description="Enable real-time GPS tracking for vehicles"
              checked={gpsTracking}
              onChange={setGpsTracking}
            />
            <ToggleRow
              title="Geofencing"
              description="Alert when vehicles enter/exit defined zones"
              checked={geofencing}
              onChange={setGeofencing}
            />
          </div>

          <div className="border-t border-slate-100 pt-6">
            <h3 className="text-sm font-semibold text-slate-900 mb-4">Preventive Maintenance</h3>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
              <div className="space-y-1.5">
                <label className="block text-sm font-medium text-slate-700">Interval (km)</label>
                <input
                  type="number"
                  value={maintIntervalKm}
                  onChange={(e) => setMaintIntervalKm(e.target.value)}
                  className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
                />
              </div>
              <div className="space-y-1.5">
                <label className="block text-sm font-medium text-slate-700">Interval (days)</label>
                <input
                  type="number"
                  value={maintIntervalDays}
                  onChange={(e) => setMaintIntervalDays(e.target.value)}
                  className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
                />
              </div>
            </div>
          </div>

          <div className="flex justify-end pt-2">
            <button
              onClick={handleSaveOperations}
              disabled={saving}
              className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white text-sm font-semibold rounded-xl hover:bg-blue-700 transition-colors disabled:opacity-50"
            >
              {saving ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
              Save Operations
            </button>
          </div>
        </div>
      )}

      {activeTab === "account" && (
        <div className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm space-y-6">
          <h2 className="text-lg font-semibold text-slate-900">Change Password</h2>

          <div className="max-w-md space-y-5">
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Current Password</label>
              <div className="relative">
                <input
                  type={showOld ? "text" : "password"}
                  value={oldPassword}
                  onChange={(e) => setOldPassword(e.target.value)}
                  className="w-full px-3.5 py-2.5 pr-10 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
                />
                <button
                  type="button"
                  onClick={() => setShowOld(!showOld)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
                >
                  {showOld ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">New Password</label>
              <div className="relative">
                <input
                  type={showNew ? "text" : "password"}
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                  className="w-full px-3.5 py-2.5 pr-10 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
                />
                <button
                  type="button"
                  onClick={() => setShowNew(!showNew)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
                >
                  {showNew ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>
            </div>
            <div className="space-y-1.5">
              <label className="block text-sm font-medium text-slate-700">Confirm New Password</label>
              <input
                type="password"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
              />
            </div>
          </div>

          <div className="flex justify-end pt-2">
            <button
              onClick={handleChangePassword}
              disabled={changingPassword || !oldPassword || !newPassword || !confirmPassword}
              className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white text-sm font-semibold rounded-xl hover:bg-blue-700 transition-colors disabled:opacity-50"
            >
              {changingPassword ? <Loader2 className="w-4 h-4 animate-spin" /> : <KeyRound className="w-4 h-4" />}
              Change Password
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

function ToggleRow({
  title,
  description,
  checked,
  onChange,
}: {
  title: string;
  description: string;
  checked: boolean;
  onChange: (v: boolean) => void;
}) {
  return (
    <div className="flex items-center gap-4 p-4 rounded-xl hover:bg-slate-50/50 transition-colors">
      <div className="flex-1">
        <p className="text-sm font-semibold text-slate-800">{title}</p>
        <p className="text-xs text-slate-400 mt-0.5">{description}</p>
      </div>
      <label className="relative inline-flex items-center cursor-pointer">
        <input
          type="checkbox"
          checked={checked}
          onChange={(e) => onChange(e.target.checked)}
          className="sr-only peer"
        />
        <div className="w-11 h-6 bg-slate-200 peer-focus:ring-2 peer-focus:ring-blue-300 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-slate-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-blue-600" />
      </label>
    </div>
  );
}
