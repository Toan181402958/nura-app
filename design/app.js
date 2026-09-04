// Sound Data
const soundsData = [
  { id: 1, name: "Ocean Waves", category: "nature", duration: "15 min", emoji: "🌊", isPremium: false, freq: 120 },
  { id: 2, name: "Rain Forest", category: "rain", duration: "18 min", emoji: "🌧️", isPremium: true, freq: 200 },
  { id: 3, name: "Thunderstorm", category: "rain", duration: "20 min", emoji: "🌩️", isPremium: true, freq: 80 },
  { id: 4, name: "Cozy Fireplace", category: "nature", duration: "12 min", emoji: "🔥", isPremium: false, freq: 350 },
  { id: 5, name: "Gentle Wind", category: "nature", duration: "10 min", emoji: "💨", isPremium: false, freq: 150 },
  { id: 6, name: "Night Crickets", category: "nature", duration: "25 min", emoji: "🦗", isPremium: false, freq: 800 },
  { id: 7, name: "Brown Noise", category: "noise", duration: "30 min", emoji: "🔊", isPremium: true, freq: 100 },
  { id: 8, name: "Tibetan Bowl", category: "music", duration: "15 min", emoji: "🥣", isPremium: true, freq: 432 },
];

// Local DB Default Data Model
let userLocalData = {
  name: "Mindful Traveler",
  totalMinutes: 0,
  totalSessions: 0,
  streakDays: 1,
  lastSessionDate: null,
  loggedMoods: []
};

// Load from LocalStorage
function loadLocalDatabase() {
  const saved = localStorage.getItem("nura_local_db");
  if (saved) {
    try {
      userLocalData = JSON.parse(saved);
    } catch(e) {
      console.log("Local DB reset");
    }
  } else {
    saveLocalDatabase();
  }
  updateProfileUI();
}

function saveLocalDatabase() {
  localStorage.setItem("nura_local_db", JSON.stringify(userLocalData));
}

function updateProfileUI() {
  const nameEl = document.getElementById("profileUserName");
  const minsEl = document.getElementById("profileTotalMins");
  const sessionsEl = document.getElementById("profileTotalSessions");
  const streakEl = document.getElementById("profileStreakDays");
  const homeGreetingName = document.querySelector(".user-name");

  if (nameEl) nameEl.textContent = userLocalData.name;
  if (homeGreetingName) homeGreetingName.textContent = userLocalData.name;
  if (minsEl) minsEl.textContent = userLocalData.totalMinutes;
  if (sessionsEl) sessionsEl.textContent = userLocalData.totalSessions;
  if (streakEl) streakEl.textContent = `${userLocalData.streakDays} 🔥`;
}

function editUserNamePrompt() {
  const newName = prompt("Enter your preferred name:", userLocalData.name);
  if (newName && newName.trim() !== "") {
    userLocalData.name = newName.trim();
    saveLocalDatabase();
    updateProfileUI();
  }
}

let currentTimerInterval = null;
let timerSecondsRemaining = 300;
let totalTimerDuration = 300;
let isTimerRunning = false;
let selectedPremiumSound = null;
let adCountdownTimer = null;
let activePlayingSoundId = null;

// Web Audio API Synth Engine for Real Ambient Audio
let audioCtx = null;
let activeOscillator = null;
let activeGainNode = null;

function getAudioContext() {
  if (!audioCtx) {
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
  }
  if (audioCtx.state === 'suspended') {
    audioCtx.resume();
  }
  return audioCtx;
}

function playAmbientSynth(freq) {
  try {
    stopAmbientSynth();
    const ctx = getAudioContext();
    
    const bufferSize = ctx.sampleRate * 2;
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const output = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      output[i] = Math.random() * 2 - 1;
    }

    const whiteNoise = ctx.createBufferSource();
    whiteNoise.buffer = buffer;
    whiteNoise.loop = true;

    const filter = ctx.createBiquadFilter();
    filter.type = 'lowpass';
    filter.frequency.setValueAtTime(freq || 180, ctx.currentTime);

    activeGainNode = ctx.createGain();
    activeGainNode.gain.setValueAtTime(0.15, ctx.currentTime);

    whiteNoise.connect(filter);
    filter.connect(activeGainNode);
    activeGainNode.connect(ctx.destination);

    whiteNoise.start();
    activeOscillator = whiteNoise;
  } catch (e) {
    console.log("Audio play error:", e);
  }
}

function stopAmbientSynth() {
  if (activeOscillator) {
    try { activeOscillator.stop(); } catch(e){}
    activeOscillator = null;
  }
}

// Initialize
document.addEventListener("DOMContentLoaded", () => {
  loadLocalDatabase();
  renderSounds(soundsData);
  updateClock();
  setInterval(updateClock, 1000);
});

function updateClock() {
  const now = new Date();
  const hours = String(now.getHours()).padStart(2, '0');
  const mins = String(now.getMinutes()).padStart(2, '0');
  const clockEl = document.getElementById("currentTime");
  if (clockEl) clockEl.textContent = `${hours}:${mins}`;
}

// Device Switcher
function setDevice(mode) {
  const wrapper = document.getElementById("mobileWrapper");
  const btnPhone = document.getElementById("btnPhoneView");
  const btnFull = document.getElementById("btnFullView");

  if (mode === 'iphone') {
    wrapper.classList.remove('full-mode');
    wrapper.classList.add('iphone-mode');
    btnPhone.classList.add('active');
    btnFull.classList.remove('active');
  } else {
    wrapper.classList.remove('iphone-mode');
    wrapper.classList.add('full-mode');
    btnFull.classList.add('active');
    btnPhone.classList.remove('active');
  }
}

// Navigation
function navigateTo(screenId) {
  document.querySelectorAll(".screen").forEach(s => s.classList.remove("active"));
  
  const target = document.getElementById(screenId);
  if (target) target.classList.add("active");

  const bottomNav = document.getElementById("bottomNav");
  const admobBanner = document.getElementById("admobBanner");

  if (screenId === "screen-splash" || screenId === "screen-timer") {
    bottomNav.style.display = "none";
    admobBanner.style.display = "none";
  } else {
    bottomNav.style.display = "flex";
    admobBanner.style.display = "block";
  }

  document.querySelectorAll(".nav-item").forEach(btn => btn.classList.remove("active"));
  if (screenId === "screen-home") document.getElementById("nav-home")?.classList.add("active");
  if (screenId === "screen-sounds") document.getElementById("nav-sounds")?.classList.add("active");
  if (screenId === "screen-sleep") document.getElementById("nav-sleep")?.classList.add("active");
  if (screenId === "screen-profile") document.getElementById("nav-profile")?.classList.add("active");
}

// Sound Library Logic
function renderSounds(items) {
  const grid = document.getElementById("soundsGrid");
  if (!grid) return;
  grid.innerHTML = "";

  items.forEach(sound => {
    const isPlaying = activePlayingSoundId === sound.id;
    const card = document.createElement("div");
    card.className = `sound-item glass-card interactive ${isPlaying ? 'playing' : ''}`;
    card.onclick = () => selectSound(sound);

    card.innerHTML = `
      ${sound.isPremium ? '<span class="crown-badge">👑</span>' : ''}
      <div class="sound-emoji">${sound.emoji}</div>
      <div class="sound-title">${sound.name}</div>
      <div class="sound-duration">${sound.duration}</div>
      ${isPlaying ? '<div class="playing-indicator">▶ Playing</div>' : ''}
    `;
    grid.appendChild(card);
  });
}

function filterCategory(cat, pillBtn) {
  document.querySelectorAll(".pill").forEach(p => p.classList.remove("active"));
  if (pillBtn) pillBtn.classList.add("active");

  if (cat === "all") {
    renderSounds(soundsData);
  } else {
    const filtered = soundsData.filter(s => s.category === cat);
    renderSounds(filtered);
  }
}

function filterSounds(query) {
  const q = query.toLowerCase().trim();
  const filtered = soundsData.filter(s => s.name.toLowerCase().includes(q));
  renderSounds(filtered);
}

function selectSound(sound) {
  if (sound.isPremium) {
    selectedPremiumSound = sound;
    showRewardedAd(sound.name);
  } else {
    activePlayingSoundId = sound.id;
    renderSounds(soundsData);
    playAmbientSynth(sound.freq);
    startSession(sound.name, 15);
  }
}

// Sleep Sanctuary Logic
function playSleepStory(title, isPremium) {
  if (isPremium) {
    selectedPremiumSound = { name: title, id: 99, freq: 100 };
    showRewardedAd(title);
  } else {
    playAmbientSynth(110);
    startSession(`📖 ${title}`, 30);
  }
}

function showSleepTimerModal() {
  alert("⏱️ Sleep Fade-Out Timer set for 30 minutes! Music will automatically fade out when you fall asleep.");
}

// AdMob Simulation — Rewarded Video Ad
function showRewardedAd(soundName) {
  const modal = document.getElementById("rewardedAdModal");
  document.getElementById("lockedSoundName").textContent = soundName;
  modal.classList.add("active");

  let countdown = 5;
  const countEl = document.getElementById("videoCountdown");
  const claimBtn = document.getElementById("claimRewardBtn");
  countEl.textContent = countdown;
  claimBtn.disabled = true;
  claimBtn.textContent = `Reward Unlocking in ${countdown}s...`;

  clearInterval(adCountdownTimer);
  adCountdownTimer = setInterval(() => {
    countdown--;
    if (countdown > 0) {
      countEl.textContent = countdown;
      claimBtn.textContent = `Reward Unlocking in ${countdown}s...`;
    } else {
      clearInterval(adCountdownTimer);
      countEl.textContent = "✓";
      claimBtn.disabled = false;
      claimBtn.textContent = "Claim Reward & Start Session";
    }
  }, 1000);
}

function claimReward() {
  const modal = document.getElementById("rewardedAdModal");
  modal.classList.remove("active");
  if (selectedPremiumSound) {
    activePlayingSoundId = selectedPremiumSound.id;
    renderSounds(soundsData);
    playAmbientSynth(selectedPremiumSound.freq || 150);
    startSession(selectedPremiumSound.name + " (Unlocked)", 30);
  }
}

// Session Timer Logic & Local Persistence Increment
function startSession(title, minutes) {
  document.getElementById("activeSessionName").textContent = title;
  timerSecondsRemaining = minutes * 60;
  totalTimerDuration = minutes * 60;
  updateTimerDisplay();
  navigateTo("screen-timer");
  isTimerRunning = true;
  document.getElementById("playPauseBtn").textContent = "⏸";

  if (!activePlayingSoundId) {
    playAmbientSynth(150);
  }

  clearInterval(currentTimerInterval);
  currentTimerInterval = setInterval(tickTimer, 1000);
}

function tickTimer() {
  if (!isTimerRunning) return;

  if (timerSecondsRemaining > 0) {
    timerSecondsRemaining--;
    updateTimerDisplay();
  } else {
    clearInterval(currentTimerInterval);
    isTimerRunning = false;
    stopAmbientSynth();
    
    // Increment stats in Local DB
    const minutesCompleted = Math.round(totalTimerDuration / 60);
    userLocalData.totalMinutes += minutesCompleted;
    userLocalData.totalSessions += 1;
    saveLocalDatabase();
    updateProfileUI();

    showInterstitialAd();
  }
}

function updateTimerDisplay() {
  const mins = Math.floor(timerSecondsRemaining / 60);
  const secs = Math.floor(timerSecondsRemaining % 60);
  const display = `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
  document.getElementById("timerDisplay").textContent = display;

  const progressCircle = document.getElementById("timerProgress");
  if (progressCircle && totalTimerDuration > 0) {
    const fraction = timerSecondsRemaining / totalTimerDuration;
    const offset = 565 * (1 - fraction);
    progressCircle.style.strokeDashoffset = offset;
  }

  const breathEl = document.getElementById("breathInstruction");
  const cycleTime = timerSecondsRemaining % 19;
  if (cycleTime > 15) {
    breathEl.textContent = "Inhale slowly (4s)...";
    breathEl.style.color = "var(--primary-mint)";
  } else if (cycleTime > 8) {
    breathEl.textContent = "Hold your breath (7s)...";
    breathEl.style.color = "#F59E0B";
  } else {
    breathEl.textContent = "Exhale gently (8s)...";
    breathEl.style.color = "var(--secondary-purple)";
  }
}

function toggleTimer() {
  isTimerRunning = !isTimerRunning;
  const btn = document.getElementById("playPauseBtn");
  btn.textContent = isTimerRunning ? "⏸" : "▶";
  if (!isTimerRunning) {
    stopAmbientSynth();
  } else {
    playAmbientSynth(180);
  }
}

function addTimerMinutes(mins) {
  timerSecondsRemaining = Math.max(0, timerSecondsRemaining + mins * 60);
  totalTimerDuration = Math.max(totalTimerDuration, timerSecondsRemaining);
  updateTimerDisplay();
}

function endSessionEarly() {
  clearInterval(currentTimerInterval);
  isTimerRunning = false;
  stopAmbientSynth();

  // Save partial session mins
  const minsDone = Math.max(1, Math.round((totalTimerDuration - timerSecondsRemaining) / 60));
  userLocalData.totalMinutes += minsDone;
  userLocalData.totalSessions += 1;
  saveLocalDatabase();
  updateProfileUI();

  showInterstitialAd();
}

// AdMob Simulation — Interstitial Ad
function showInterstitialAd() {
  const modal = document.getElementById("interstitialAdModal");
  modal.classList.add("active");
}

function closeInterstitial() {
  const modal = document.getElementById("interstitialAdModal");
  modal.classList.remove("active");
  navigateTo("screen-home");
}

// Drawer Toggle
function toggleMixerDrawer() {
  const drawer = document.getElementById("mixerDrawer");
  const backdrop = document.getElementById("mixerBackdrop");
  if (drawer) drawer.classList.toggle("open");
  if (backdrop) backdrop.classList.toggle("open");
}

function adjustVolume(track, val) {
  if (activeGainNode) {
    activeGainNode.gain.setValueAtTime((val / 100) * 0.25, audioCtx.currentTime);
  }
}

// Mood Log Local Persistence
function logMood(moodText) {
  const textEl = document.getElementById("moodStatusText");
  textEl.textContent = `Logged: ${moodText} for today! ✨`;
  userLocalData.loggedMoods.push({ date: new Date().toISOString(), mood: moodText });
  saveLocalDatabase();
}
