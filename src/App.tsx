import React, {useState} from 'react';
import {
  FolderTree,
  Play,
  FileCode,
  Sparkles,
  Download,
  Copy,
  Check,
  Terminal,
  Smartphone,
  Layers,
  Settings,
  HelpCircle,
  ExternalLink,
  Cpu,
  RefreshCw,
  Code2
} from 'lucide-react';
import JSZip from 'jszip';
import {GODOT_PROJECT_FILES, ANDROID_EXPORT_GUIDE, GodotFile} from './godotProject';

type ActiveTab = 'simulator' | 'files' | 'ai' | 'guide';

export default function App() {
  const [activeTab, setActiveTab] = useState<ActiveTab>('simulator');
  const [selectedFile, setSelectedFile] = useState<GodotFile>(GODOT_PROJECT_FILES[1]); // default to main_menu.tscn
  const [copiedFile, setCopiedFile] = useState(false);
  const [isDownloading, setIsDownloading] = useState(false);

  // Simulator state
  const [simScene, setSimScene] = useState<'main_menu' | 'game' | 'meta_upgrade' | 'settings'>('main_menu');
  const [consoleLogs, setConsoleLogs] = useState<string[]>([
    'Godot Engine v4.3.0.stable.official [77dcf97d8]',
    'OpenGL API 4.3 Core Profile - Forward Plus Renderer',
    'Loaded project at: res://project.godot',
    'Tetristopia Main Menu initialized successfully.'
  ]);
  const [exitNotification, setExitNotification] = useState(false);

  // AI Assistant state
  const [aiPrompt, setAiPrompt] = useState('');
  const [aiResponse, setAiResponse] = useState('');
  const [aiLoading, setAiLoading] = useState(false);

  // Handle file copy
  const handleCopyCode = (content: string) => {
    navigator.clipboard.writeText(content);
    setCopiedFile(true);
    setTimeout(() => setCopiedFile(false), 2000);
  };

  // Handle single file download
  const handleDownloadFile = (file: GodotFile) => {
    const blob = new Blob([file.content], {type: 'text/plain;charset=utf-8'});
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = file.name;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  };

  // Handle full ZIP download
  const handleDownloadZip = async () => {
    setIsDownloading(true);
    try {
      const zip = new JSZip();
      
      GODOT_PROJECT_FILES.forEach(file => {
        zip.file(file.path, file.content);
      });
      
      // Add README.md
      zip.file('README.md', `# Tetristopia Godot 4.3 Starter Project\n\nAndroid landscape starter project with glowing neon theme.\n\n## Quick Start\n1. Open Godot 4.3.\n2. Click 'Import' and select project.godot.\n3. Run the project (F5).`);

      const content = await zip.generateAsync({type: 'blob'});
      const url = URL.createObjectURL(content);
      const a = document.createElement('a');
      a.href = url;
      a.download = 'tetristopia_godot_project.zip';
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
    } catch (err) {
      console.error('Failed to create ZIP:', err);
    } finally {
      setIsDownloading(false);
    }
  };

  // Simulator actions
  const logMessage = (msg: string) => {
    setConsoleLogs(prev => [...prev.slice(-15), `[${new Date().toLocaleTimeString()}] ${msg}`]);
  };

  const handleSimAction = (action: 'start' | 'meta' | 'setting' | 'exit' | 'back') => {
    if (action === 'start') {
      logMessage('Transitioning to Start scene (res://scenes/game.tscn)');
      setSimScene('game');
    } else if (action === 'meta') {
      logMessage('Transitioning to Meta uograde scene (res://scenes/meta_upgrade.tscn)');
      setSimScene('meta_upgrade');
    } else if (action === 'setting') {
      logMessage('Transitioning to Settings scene (res://scenes/settings.tscn)');
      setSimScene('settings');
    } else if (action === 'exit') {
      logMessage('Exiting Tetristopia (get_tree().quit())');
      setExitNotification(true);
      setTimeout(() => setExitNotification(false), 3000);
    } else if (action === 'back') {
      logMessage('Returning to Main Menu (res://scenes/main_menu.tscn)');
      setSimScene('main_menu');
    }
  };

  // AI Generation
  const handleAiGenerate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!aiPrompt.trim() || aiLoading) return;

    setAiLoading(true);
    setAiResponse('');

    try {
      const res = await fetch('/api/ai/generate', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({
          prompt: aiPrompt,
          context: 'Tetristopia Godot 4.3 Android Landscape Project with neon theme. Main menu has Start, Meta uograde, Setting, Exit.'
        })
      });

      const data = await res.json();
      if (data.error) {
        setAiResponse(`Error: ${data.error}`);
      } else {
        setAiResponse(data.result);
      }
    } catch (err: any) {
      setAiResponse(`Network error: ${err.message || 'Failed to connect to AI assistant'}`);
    } finally {
      setAiLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#070711] text-slate-100 flex flex-col font-sans selection:bg-cyan-500/30 selection:text-cyan-200">
      {/* Top Navigation Header */}
      <header className="border-b border-cyan-500/20 bg-[#0c0c1d]/80 backdrop-blur-md sticky top-0 z-50 px-6 py-4 flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-cyan-500 to-fuchsia-600 flex items-center justify-center shadow-[0_0_15px_rgba(0,255,255,0.4)]">
            <Cpu className="w-6 h-6 text-white animate-pulse" />
          </div>
          <div>
            <div className="flex items-center gap-2">
              <h1 className="text-xl font-black tracking-wider bg-gradient-to-r from-cyan-400 via-white to-fuchsia-500 bg-clip-text text-transparent">
                TETRISTOPIA
              </h1>
              <span className="text-xs px-2 py-0.5 rounded-full bg-cyan-950/80 text-cyan-400 border border-cyan-500/30 font-mono">
                Godot 4.3
              </span>
            </div>
            <p className="text-xs text-slate-400">Android Landscape • Glowing Neon Theme</p>
          </div>
        </div>

        {/* Tab Switcher */}
        <div className="flex items-center bg-[#12122b] p-1 rounded-xl border border-slate-800">
          <button
            onClick={() => setActiveTab('simulator')}
            className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-all ${
              activeTab === 'simulator'
                ? 'bg-gradient-to-r from-cyan-500/20 to-fuchsia-500/20 text-cyan-300 border border-cyan-500/40 shadow-[0_0_10px_rgba(0,255,255,0.2)]'
                : 'text-slate-400 hover:text-white hover:bg-white/5'
            }`}
          >
            <Play className="w-4 h-4 text-cyan-400" />
            Live Preview
          </button>
          <button
            onClick={() => setActiveTab('files')}
            className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-all ${
              activeTab === 'files'
                ? 'bg-gradient-to-r from-cyan-500/20 to-fuchsia-500/20 text-cyan-300 border border-cyan-500/40 shadow-[0_0_10px_rgba(0,255,255,0.2)]'
                : 'text-slate-400 hover:text-white hover:bg-white/5'
            }`}
          >
            <FolderTree className="w-4 h-4 text-fuchsia-400" />
            Project Files ({GODOT_PROJECT_FILES.length})
          </button>
          <button
            onClick={() => setActiveTab('ai')}
            className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-all ${
              activeTab === 'ai'
                ? 'bg-gradient-to-r from-cyan-500/20 to-fuchsia-500/20 text-cyan-300 border border-cyan-500/40 shadow-[0_0_10px_rgba(0,255,255,0.2)]'
                : 'text-slate-400 hover:text-white hover:bg-white/5'
            }`}
          >
            <Sparkles className="w-4 h-4 text-cyan-400" />
            AI GDScript Assistant
          </button>
          <button
            onClick={() => setActiveTab('guide')}
            className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-all ${
              activeTab === 'guide'
                ? 'bg-gradient-to-r from-cyan-500/20 to-fuchsia-500/20 text-cyan-300 border border-cyan-500/40 shadow-[0_0_10px_rgba(0,255,255,0.2)]'
                : 'text-slate-400 hover:text-white hover:bg-white/5'
            }`}
          >
            <Smartphone className="w-4 h-4 text-fuchsia-400" />
            Export Guide
          </button>
        </div>

        {/* Action Download ZIP */}
        <button
          onClick={handleDownloadZip}
          disabled={isDownloading}
          className="flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-cyan-500 to-fuchsia-600 text-white font-semibold text-sm shadow-[0_0_20px_rgba(0,255,255,0.3)] hover:shadow-[0_0_30px_rgba(255,0,127,0.5)] transition-all transform hover:-translate-y-0.5 active:translate-y-0 disabled:opacity-50 cursor-pointer"
        >
          {isDownloading ? (
            <RefreshCw className="w-4 h-4 animate-spin" />
          ) : (
            <Download className="w-4 h-4" />
          )}
          Download Project ZIP
        </button>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 max-w-7xl w-full mx-auto p-6 flex flex-col">
        {/* Exit Notification Toast */}
        {exitNotification && (
          <div className="fixed bottom-8 right-8 z-50 bg-[#12122b] border border-fuchsia-500/50 p-4 rounded-xl shadow-[0_0_30px_rgba(255,0,127,0.4)] flex items-center gap-3 animate-bounce">
            <div className="w-3 h-3 rounded-full bg-fuchsia-500 animate-ping" />
            <div>
              <p className="font-bold text-sm text-fuchsia-400">Application Quit Triggered</p>
              <p className="text-xs text-slate-300">GDScript: get_tree().quit() called successfully.</p>
            </div>
          </div>
        )}

        {/* TAB 1: LIVE SIMULATOR */}
        {activeTab === 'simulator' && (
          <div className="flex flex-col gap-6 animate-fadeIn">
            {/* Simulator Header description */}
            <div className="bg-[#101026] border border-cyan-500/20 p-5 rounded-2xl flex flex-col md:flex-row items-center justify-between gap-4">
              <div>
                <h2 className="text-lg font-bold text-cyan-300 flex items-center gap-2">
                  <Play className="w-5 h-5 text-cyan-400" />
                  Interactive Godot 4 Android Landscape Viewport
                </h2>
                <p className="text-sm text-slate-400 mt-1">
                  Test the exact main menu layout and GDScript placeholder actions. Designed for 1280x720 mobile landscape screens with glowing neon cyan & magenta aesthetics.
                </p>
              </div>
              <div className="flex items-center gap-2">
                <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-cyan-950/60 text-cyan-400 border border-cyan-500/30 text-xs font-mono">
                  <span className="w-2 h-2 rounded-full bg-cyan-400 animate-pulse" />
                  Scene: res://scenes/{simScene === 'main_menu' ? 'main_menu.tscn' : `${simScene}.tscn`}
                </span>
              </div>
            </div>

            {/* Viewport Frame (Android Landscape 16:9 aspect ratio container) */}
            <div className="relative w-full aspect-[16/9] max-w-5xl mx-auto bg-[#030308] rounded-2xl border-4 border-cyan-500/40 shadow-[0_0_50px_rgba(0,255,255,0.15)] overflow-hidden flex flex-col">
              {/* Device Notch / Status bar simulation */}
              <div className="bg-[#0c0c1d] px-6 py-2 border-b border-cyan-500/20 flex items-center justify-between text-xs text-slate-400 font-mono">
                <div className="flex items-center gap-2">
                  <span className="text-cyan-400 font-bold">Android 14</span>
                  <span>•</span>
                  <span>Landscape (1280x720)</span>
                </div>
                <div className="flex items-center gap-3">
                  <span>🔋 98%</span>
                  <span>📶 5G</span>
                  <span className="text-fuchsia-400 font-bold">FPS: 60.0</span>
                </div>
              </div>

              {/* Godot Viewport Content */}
              <div className="flex-1 relative flex items-center justify-center p-8 bg-[#0c0c19]">
                {/* Background Grid Accent Lines */}
                <div className="absolute inset-0 bg-[linear-gradient(to_right,#00ffff08_1px,transparent_1px),linear-gradient(to_bottom,#00ffff08_1px,transparent_1px)] bg-[size:40px_40px] pointer-events-none" />

                {/* SCENE 1: MAIN MENU */}
                {simScene === 'main_menu' && (
                  <div className="relative z-10 w-full max-w-lg flex flex-col items-center justify-center gap-6 animate-fadeIn">
                    <div className="text-center">
                      <h1 className="text-5xl md:text-6xl font-black tracking-wider text-cyan-300 drop-shadow-[0_0_20px_rgba(0,255,255,0.6)]">
                        Tetristopia
                      </h1>
                      <p className="text-xs tracking-widest text-fuchsia-400 font-mono mt-2 uppercase">
                        Godot 4.3 Android Landscape Starter
                      </p>
                    </div>

                    <div className="w-full flex flex-col gap-3.5 mt-2">
                      <button
                        onClick={() => handleSimAction('start')}
                        className="w-full py-4 rounded-xl bg-[#151538] hover:bg-cyan-500/20 text-white font-bold text-lg border-2 border-cyan-500/60 shadow-[0_0_20px_rgba(0,255,255,0.2)] hover:shadow-[0_0_30px_rgba(0,255,255,0.4)] transition-all transform hover:scale-[1.02] active:scale-[0.98] cursor-pointer flex items-center justify-center gap-3"
                      >
                        <Play className="w-5 h-5 text-cyan-400 fill-cyan-400" />
                        Start
                      </button>

                      <button
                        onClick={() => handleSimAction('meta')}
                        className="w-full py-4 rounded-xl bg-[#151538] hover:bg-fuchsia-500/20 text-white font-bold text-lg border-2 border-fuchsia-500/60 shadow-[0_0_20px_rgba(255,0,127,0.2)] hover:shadow-[0_0_30px_rgba(255,0,127,0.4)] transition-all transform hover:scale-[1.02] active:scale-[0.98] cursor-pointer flex items-center justify-center gap-3"
                      >
                        <Sparkles className="w-5 h-5 text-fuchsia-400 fill-fuchsia-400" />
                        Meta uograde
                      </button>

                      <button
                        onClick={() => handleSimAction('setting')}
                        className="w-full py-4 rounded-xl bg-[#151538] hover:bg-cyan-500/20 text-white font-bold text-lg border-2 border-cyan-500/60 shadow-[0_0_20px_rgba(0,255,255,0.2)] hover:shadow-[0_0_30px_rgba(0,255,255,0.4)] transition-all transform hover:scale-[1.02] active:scale-[0.98] cursor-pointer flex items-center justify-center gap-3"
                      >
                        <Settings className="w-5 h-5 text-cyan-400" />
                        Setting
                      </button>

                      <button
                        onClick={() => handleSimAction('exit')}
                        className="w-full py-4 rounded-xl bg-[#1d121c] hover:bg-rose-500/20 text-rose-300 font-bold text-lg border-2 border-rose-500/60 shadow-[0_0_20px_rgba(244,63,94,0.2)] hover:shadow-[0_0_30px_rgba(244,63,94,0.4)] transition-all transform hover:scale-[1.02] active:scale-[0.98] cursor-pointer flex items-center justify-center gap-3"
                      >
                        <RefreshCw className="w-5 h-5 text-rose-400" />
                        Exit
                      </button>
                    </div>
                  </div>
                )}

                {/* SCENE 2: GAME (START) PLACEHOLDER */}
                {simScene === 'game' && (
                  <div className="relative z-10 w-full max-w-lg flex flex-col items-center justify-center gap-6 animate-fadeIn text-center">
                    <div className="w-16 h-16 rounded-2xl bg-cyan-500/20 border-2 border-cyan-500 flex items-center justify-center shadow-[0_0_30px_rgba(0,255,255,0.4)]">
                      <Play className="w-8 h-8 text-cyan-400" />
                    </div>
                    <div>
                      <h2 className="text-3xl font-black text-cyan-300">Start Scene (Gameplay)</h2>
                      <p className="text-sm text-slate-300 mt-2">
                        GDScript successfully loaded <code className="text-cyan-400 font-mono">res://scenes/game.tscn</code>. Ready for Tetris board implementation.
                      </p>
                    </div>
                    <button
                      onClick={() => handleSimAction('back')}
                      className="px-8 py-3 rounded-xl bg-cyan-500 hover:bg-cyan-400 text-slate-950 font-bold text-base shadow-[0_0_20px_rgba(0,255,255,0.4)] transition-all cursor-pointer"
                    >
                      Back to Menu
                    </button>
                  </div>
                )}

                {/* SCENE 3: META UOGRADE PLACEHOLDER */}
                {simScene === 'meta_upgrade' && (
                  <div className="relative z-10 w-full max-w-lg flex flex-col items-center justify-center gap-6 animate-fadeIn text-center">
                    <div className="w-16 h-16 rounded-2xl bg-fuchsia-500/20 border-2 border-fuchsia-500 flex items-center justify-center shadow-[0_0_30px_rgba(255,0,127,0.4)]">
                      <Sparkles className="w-8 h-8 text-fuchsia-400" />
                    </div>
                    <div>
                      <h2 className="text-3xl font-black text-fuchsia-300">Meta uograde Menu</h2>
                      <p className="text-sm text-slate-300 mt-2">
                        GDScript successfully loaded <code className="text-fuchsia-400 font-mono">res://scenes/meta_upgrade.tscn</code>. Persistent upgrades and skill trees go here.
                      </p>
                    </div>
                    <button
                      onClick={() => handleSimAction('back')}
                      className="px-8 py-3 rounded-xl bg-fuchsia-500 hover:bg-fuchsia-400 text-slate-950 font-bold text-base shadow-[0_0_20px_rgba(255,0,127,0.4)] transition-all cursor-pointer"
                    >
                      Back to Menu
                    </button>
                  </div>
                )}

                {/* SCENE 4: SETTING PLACEHOLDER */}
                {simScene === 'settings' && (
                  <div className="relative z-10 w-full max-w-lg flex flex-col items-center justify-center gap-6 animate-fadeIn text-center">
                    <div className="w-16 h-16 rounded-2xl bg-cyan-500/20 border-2 border-cyan-500 flex items-center justify-center shadow-[0_0_30px_rgba(0,255,255,0.4)]">
                      <Settings className="w-8 h-8 text-cyan-400" />
                    </div>
                    <div>
                      <h2 className="text-3xl font-black text-cyan-300">Setting</h2>
                      <p className="text-sm text-slate-300 mt-2">
                        GDScript successfully loaded <code className="text-cyan-400 font-mono">res://scenes/settings.tscn</code>. Configure audio, touch sensitivity, and neon glow intensity.
                      </p>
                    </div>
                    <button
                      onClick={() => handleSimAction('back')}
                      className="px-8 py-3 rounded-xl bg-cyan-500 hover:bg-cyan-400 text-slate-950 font-bold text-base shadow-[0_0_20px_rgba(0,255,255,0.4)] transition-all cursor-pointer"
                    >
                      Back to Menu
                    </button>
                  </div>
                )}
              </div>

              {/* Godot Output Console Drawer */}
              <div className="bg-[#05050f] border-t border-cyan-500/20 p-4 font-mono text-xs flex flex-col gap-2 max-h-40 overflow-y-auto">
                <div className="flex items-center justify-between text-slate-500 border-b border-slate-800 pb-1">
                  <span className="flex items-center gap-1.5 text-cyan-400">
                    <Terminal className="w-3.5 h-3.5" />
                    Godot Output Console (stdout)
                  </span>
                  <span>Godot v4.3.0</span>
                </div>
                <div className="space-y-1 text-slate-300">
                  {consoleLogs.map((log, idx) => (
                    <div key={idx} className="flex items-start gap-2">
                      <span className="text-cyan-500/60">&gt;</span>
                      <span className={log.includes('successfully') ? 'text-cyan-300' : log.includes('Exiting') ? 'text-fuchsia-400 font-bold' : ''}>
                        {log}
                      </span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        )}

        {/* TAB 2: PROJECT FILES VIEWER */}
        {activeTab === 'files' && (
          <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 animate-fadeIn">
            {/* File Tree Sidebar */}
            <div className="bg-[#101026] border border-cyan-500/20 rounded-2xl p-4 flex flex-col gap-3">
              <div className="flex items-center justify-between pb-2 border-b border-slate-800">
                <h3 className="font-bold text-sm text-cyan-300 flex items-center gap-2">
                  <FolderTree className="w-4 h-4 text-cyan-400" />
                  Project Structure
                </h3>
                <span className="text-xs px-2 py-0.5 rounded bg-cyan-950 text-cyan-400 font-mono">
                  Godot 4.3
                </span>
              </div>
              <div className="space-y-1 overflow-y-auto max-h-[600px] pr-1">
                {GODOT_PROJECT_FILES.map((file) => {
                  const isSelected = selectedFile.path === file.path;
                  return (
                    <button
                      key={file.path}
                      onClick={() => setSelectedFile(file)}
                      className={`w-full text-left px-3 py-2.5 rounded-xl text-sm font-mono flex items-center justify-between transition-all cursor-pointer ${
                        isSelected
                          ? 'bg-cyan-500/20 text-cyan-300 border border-cyan-500/50 shadow-[0_0_10px_rgba(0,255,255,0.15)]'
                          : 'text-slate-300 hover:bg-white/5 hover:text-white'
                      }`}
                    >
                      <div className="flex items-center gap-2 truncate">
                        <FileCode className={`w-4 h-4 shrink-0 ${file.category === 'script' ? 'text-fuchsia-400' : file.category === 'scene' ? 'text-cyan-400' : 'text-amber-400'}`} />
                        <span className="truncate">{file.path}</span>
                      </div>
                      <span className="text-[10px] uppercase px-1.5 py-0.5 rounded bg-black/40 text-slate-400 shrink-0">
                        {file.category}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Code Editor & Inspection Panel */}
            <div className="lg:col-span-3 bg-[#101026] border border-cyan-500/20 rounded-2xl flex flex-col overflow-hidden shadow-xl">
              {/* File Header */}
              <div className="bg-[#0c0c1d] px-6 py-4 border-b border-cyan-500/20 flex flex-wrap items-center justify-between gap-4">
                <div>
                  <div className="flex items-center gap-2">
                    <h3 className="font-bold text-base text-white font-mono">{selectedFile.path}</h3>
                    <span className="text-xs px-2 py-0.5 rounded-full bg-cyan-950 text-cyan-400 border border-cyan-500/30">
                      {selectedFile.category}
                    </span>
                  </div>
                  <p className="text-xs text-slate-400 mt-1">{selectedFile.description}</p>
                </div>
                <div className="flex items-center gap-2">
                  <button
                    onClick={() => handleCopyCode(selectedFile.content)}
                    className="flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-200 text-xs font-medium transition-all cursor-pointer border border-slate-700"
                  >
                    {copiedFile ? <Check className="w-4 h-4 text-emerald-400" /> : <Copy className="w-4 h-4" />}
                    {copiedFile ? 'Copied!' : 'Copy Code'}
                  </button>
                  <button
                    onClick={() => handleDownloadFile(selectedFile)}
                    className="flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-cyan-500/20 hover:bg-cyan-500/30 text-cyan-300 text-xs font-medium transition-all cursor-pointer border border-cyan-500/40"
                  >
                    <Download className="w-4 h-4" />
                    Download File
                  </button>
                </div>
              </div>

              {/* Code Content View */}
              <div className="flex-1 p-6 bg-[#06060f] overflow-x-auto max-h-[600px]">
                <pre className="text-xs font-mono text-cyan-200/95 leading-relaxed">
                  <code>{selectedFile.content}</code>
                </pre>
              </div>
            </div>
          </div>
        )}

        {/* TAB 3: AI GDSCRIPT ASSISTANT */}
        {activeTab === 'ai' && (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 animate-fadeIn">
            <div className="lg:col-span-1 bg-[#101026] border border-cyan-500/20 rounded-2xl p-6 flex flex-col gap-4">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-cyan-500 to-fuchsia-600 flex items-center justify-center">
                  <Sparkles className="w-5 h-5 text-white" />
                </div>
                <div>
                  <h3 className="font-bold text-base text-cyan-300">Gemini GDScript Expert</h3>
                  <p className="text-xs text-slate-400">Powered by Gemini 2.5 Flash</p>
                </div>
              </div>
              <p className="text-sm text-slate-300">
                Need to add touch gestures, particle effects, score persistence, or audio buses to your Tetristopia Godot project? Ask Gemini to generate production-ready GDScript code.
              </p>

              <div className="mt-2 space-y-2">
                <span className="text-xs font-bold text-slate-400 uppercase tracking-wider">Suggested Prompts:</span>
                {[
                  'How do I add smooth touch swipe controls for Tetris pieces in GDScript?',
                  'Write a Neon Glow particle effect script in Godot 4',
                  'How to save high scores using FileAccess and JSON in Godot 4.3?',
                  'Add sound effects manager singleton (Autoload) for UI clicks'
                ].map((suggestion, idx) => (
                  <button
                    key={idx}
                    onClick={() => setAiPrompt(suggestion)}
                    className="w-full text-left text-xs bg-[#161633] hover:bg-cyan-500/10 text-cyan-300 p-2.5 rounded-xl border border-cyan-500/20 transition-all cursor-pointer"
                  >
                    💡 {suggestion}
                  </button>
                ))}
              </div>
            </div>

            <div className="lg:col-span-2 bg-[#101026] border border-cyan-500/20 rounded-2xl p-6 flex flex-col gap-6">
              <form onSubmit={handleAiGenerate} className="flex flex-col gap-4">
                <label className="text-sm font-bold text-slate-200 flex items-center gap-2">
                  <Code2 className="w-4 h-4 text-fuchsia-400" />
                  Ask AI about Godot 4.3 & GDScript development:
                </label>
                <div className="flex gap-2">
                  <input
                    type="text"
                    value={aiPrompt}
                    onChange={(e) => setAiPrompt(e.target.value)}
                    placeholder="e.g., Add screen shake effect when buttons are pressed..."
                    className="flex-1 bg-[#06060f] border border-cyan-500/30 rounded-xl px-4 py-3 text-sm text-white placeholder-slate-500 focus:outline-none focus:border-cyan-400 focus:ring-2 focus:ring-cyan-500/20"
                  />
                  <button
                    type="submit"
                    disabled={aiLoading || !aiPrompt.trim()}
                    className="px-6 py-3 rounded-xl bg-gradient-to-r from-cyan-500 to-fuchsia-600 text-white font-bold text-sm shadow-[0_0_15px_rgba(0,255,255,0.3)] hover:opacity-90 disabled:opacity-50 cursor-pointer flex items-center gap-2 shrink-0"
                  >
                    {aiLoading ? <RefreshCw className="w-4 h-4 animate-spin" /> : <Sparkles className="w-4 h-4" />}
                    Generate
                  </button>
                </div>
              </form>

              <div className="flex-1 bg-[#06060f] border border-cyan-500/20 rounded-xl p-5 min-h-[300px] overflow-y-auto">
                <div className="flex items-center justify-between pb-3 border-b border-slate-800 mb-3">
                  <span className="text-xs font-mono text-cyan-400">AI Response Output</span>
                  {aiLoading && <span className="text-xs text-fuchsia-400 animate-pulse">Generating GDScript...</span>}
                </div>
                {aiResponse ? (
                  <pre className="text-xs font-mono text-slate-200 whitespace-pre-wrap leading-relaxed">
                    {aiResponse}
                  </pre>
                ) : (
                  <div className="h-full flex flex-col items-center justify-center text-slate-500 py-16 gap-2">
                    <Sparkles className="w-8 h-8 text-cyan-500/40" />
                    <p className="text-sm">Type a prompt above or select a suggestion to generate GDScript solutions.</p>
                  </div>
                )}
              </div>
            </div>
          </div>
        )}

        {/* TAB 4: EXPORT GUIDE */}
        {activeTab === 'guide' && (
          <div className="bg-[#101026] border border-cyan-500/20 rounded-2xl p-8 animate-fadeIn max-w-4xl mx-auto w-full">
            <div className="flex items-center gap-3 pb-6 border-b border-slate-800">
              <div className="w-12 h-12 rounded-2xl bg-fuchsia-500/20 border border-fuchsia-500/50 flex items-center justify-center">
                <Smartphone className="w-6 h-6 text-fuchsia-400" />
              </div>
              <div>
                <h2 className="text-xl font-bold text-white">Android Export & Setup Guide</h2>
                <p className="text-xs text-slate-400">Godot 4.3 Android Landscape Configuration</p>
              </div>
            </div>

            <div className="mt-6 prose prose-invert max-w-none text-slate-300 text-sm leading-relaxed space-y-6">
              <div className="bg-[#06060f] p-6 rounded-xl border border-cyan-500/30">
                <h3 className="text-cyan-300 font-bold text-base mb-2">Project Screen Scaling & Orientation</h3>
                <p className="text-slate-300 text-xs">
                  Already configured in <code className="text-cyan-400 font-mono">project.godot</code>:
                </p>
                <pre className="mt-3 p-3 bg-black/50 rounded-lg text-xs font-mono text-cyan-200">
                  {`[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"`}
                </pre>
              </div>

              <div>
                <h3 className="text-white font-bold text-base mb-2">Step-by-Step Instructions</h3>
                <ol className="list-decimal pl-5 space-y-3 text-slate-300">
                  <li>Download the project ZIP using the button at the top right and extract it on your computer.</li>
                  <li>Open **Godot Engine 4.3**, click **Import**, and select the extracted <code className="text-cyan-400 font-mono">project.godot</code> file.</li>
                  <li>Go to **Project &rarr; Export...**, add an **Android** export preset, and ensure **Screen Orientation** is set to **Landscape**.</li>
                  <li>Connect your Android device via USB with **USB Debugging** enabled, then click **One-Click Deploy** in the top right corner of Godot.</li>
                </ol>
              </div>
            </div>
          </div>
        )}
      </main>

      {/* Footer */}
      <footer className="border-t border-cyan-500/20 bg-[#0c0c1d] px-6 py-4 text-center text-xs text-slate-400 flex flex-wrap items-center justify-between gap-4">
        <div>
          Tetristopia Godot 4.x Starter Project • Built for Android Landscape & Neon UI
        </div>
        <div className="flex items-center gap-4">
          <span className="text-cyan-400 font-mono">Godot Engine 4.3.0</span>
          <span>•</span>
          <span className="text-fuchsia-400 font-mono">Forward Plus Renderer</span>
        </div>
      </footer>
    </div>
  );
}
