"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  LayoutDashboard,
  Car,
  Users,
  Route,
  Fuel,
  Wrench,
  MapPin,
  BarChart3,
  Settings,
  Bell,
  LogOut,
  ChevronLeft,
  Shield,
  DollarSign,
} from "lucide-react";
import { useState } from "react";
import { useAuth } from "@/lib/auth-context";

const navigation = [
  { name: "Dashboard", href: "/dashboard", icon: LayoutDashboard },
  { name: "Vehicles", href: "/vehicles", icon: Car },
  { name: "Drivers", href: "/drivers", icon: Users },
  { name: "Trips", href: "/trips", icon: Route },
  { name: "Fuel", href: "/fuel", icon: Fuel },
  { name: "Maintenance", href: "/maintenance", icon: Wrench },
  { name: "Tracking", href: "/tracking", icon: MapPin },
  { name: "Expenses", href: "/expenses", icon: DollarSign },
  { name: "Reports", href: "/reports", icon: BarChart3 },
  { name: "Team", href: "/team", icon: Users },
];

const bottomNav = [
  { name: "Notifications", href: "/notifications", icon: Bell },
  { name: "Settings", href: "/settings", icon: Settings },
];

export function Sidebar() {
  const pathname = usePathname();
  const router = useRouter();
  const { logout } = useAuth();
  const [isCollapsed, setIsCollapsed] = useState(false);

  const handleLogout = async () => {
    await logout();
    router.push("/login");
  };

  return (
    <aside
      className={`fixed left-0 top-0 h-full flex flex-col bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 transition-all duration-300 z-50 ${
        isCollapsed ? "w-[72px]" : "w-64"
      }`}
    >
      {/* Logo */}
      <div className="h-16 flex items-center px-4 border-b border-white/10">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 bg-gradient-to-br from-blue-500 to-blue-600 rounded-xl flex items-center justify-center shadow-lg shadow-blue-500/25">
            <Shield className="w-5 h-5 text-white" />
          </div>
          {!isCollapsed && (
            <div>
              <span className="text-lg font-bold text-white tracking-tight">FleetFlow</span>
              <p className="text-[10px] text-slate-400 -mt-0.5 tracking-wider uppercase">Admin Panel</p>
            </div>
          )}
        </div>
      </div>

      {/* Main Navigation */}
      <nav className="flex-1 mt-4 px-3 overflow-y-auto">
        <ul className="space-y-1">
          {navigation.map((item) => {
            const isActive = pathname?.startsWith(item.href);
            return (
              <li key={item.name}>
                <Link
                  href={item.href}
                  className={`flex items-center gap-3 px-3 py-2.5 rounded-xl transition-all duration-200 group ${
                    isActive
                      ? "bg-blue-500/15 text-blue-400"
                      : "text-slate-400 hover:bg-white/5 hover:text-white"
                  }`}
                  title={isCollapsed ? item.name : undefined}
                >
                  <div
                    className={`w-9 h-9 rounded-lg flex items-center justify-center transition-all ${
                      isActive
                        ? "bg-blue-500/20"
                        : "bg-white/5 group-hover:bg-white/10"
                    }`}
                  >
                    <item.icon
                      className={`w-[18px] h-[18px] ${
                        isActive ? "text-blue-400" : "text-slate-400 group-hover:text-white"
                      }`}
                    />
                  </div>
                  {!isCollapsed && (
                    <span className={`text-sm font-medium ${isActive ? "text-blue-400" : ""}`}>
                      {item.name}
                    </span>
                  )}
                  {isActive && !isCollapsed && (
                    <div className="ml-auto w-1.5 h-1.5 rounded-full bg-blue-400" />
                  )}
                </Link>
              </li>
            );
          })}
        </ul>
      </nav>

      {/* Bottom Navigation */}
      <div className="px-3 pb-2 border-t border-white/10 pt-3">
        <ul className="space-y-1">
          {bottomNav.map((item) => {
            const isActive = pathname?.startsWith(item.href);
            return (
              <li key={item.name}>
                <Link
                  href={item.href}
                  className={`flex items-center gap-3 px-3 py-2.5 rounded-xl transition-all duration-200 ${
                    isActive
                      ? "bg-blue-500/15 text-blue-400"
                      : "text-slate-400 hover:bg-white/5 hover:text-white"
                  }`}
                >
                  <div className={`w-9 h-9 rounded-lg flex items-center justify-center ${isActive ? "bg-blue-500/20" : "bg-white/5"}`}>
                    <item.icon className={`w-[18px] h-[18px] ${isActive ? "text-blue-400" : "text-slate-400"}`} />
                  </div>
                  {!isCollapsed && <span className="text-sm font-medium">{item.name}</span>}
                </Link>
              </li>
            );
          })}
        </ul>

        {/* Collapse Toggle */}
        <button
          onClick={handleLogout}
          className="w-full flex items-center gap-3 px-3 py-2.5 text-slate-400 hover:bg-red-500/10 hover:text-red-400 rounded-xl transition-all"
        >
          <div className="w-9 h-9 rounded-lg flex items-center justify-center bg-white/5">
            <LogOut className="w-[18px] h-[18px]" />
          </div>
          {!isCollapsed && <span className="text-sm font-medium">Logout</span>}
        </button>
        <button
          onClick={() => setIsCollapsed(!isCollapsed)}
          className="w-full flex items-center justify-center gap-2 px-3 py-2.5 mt-1 text-slate-500 hover:bg-white/5 hover:text-white rounded-xl transition-all"
        >
          <ChevronLeft
            className={`w-5 h-5 transition-transform duration-300 ${isCollapsed ? "rotate-180" : ""}`}
          />
          {!isCollapsed && <span className="text-sm">Collapse</span>}
        </button>
      </div>
    </aside>
  );
}
