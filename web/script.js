/* ==========================================================================
   DDalGGak Landing Page Interaction Script
   Vanilla JS - Web Demo Sound Player & Theme Changer
   ========================================================================== */

document.addEventListener('DOMContentLoaded', () => {
    // Current active switch state
    let activeSwitch = 'blue';

    // Set initial body theme
    document.body.className = `theme-${activeSwitch}`;

    // Switch profile mappings
    const switches = ['blue', 'brown', 'red', 'thock'];

    // Map computer key events to virtual keys
    const keyMap = {
        'q': 'key-q', 'w': 'key-w', 'e': 'key-e', 'r': 'key-r', 't': 'key-t',
        'y': 'key-y', 'u': 'key-u', 'i': 'key-i', 'o': 'key-o', 'p': 'key-p',
        'a': 'key-a', 's': 'key-s', 'd': 'key-d', 'f': 'key-f', 'g': 'key-g',
        'h': 'key-h', 'j': 'key-j', 'k': 'key-k', 'l': 'key-l',
        'z': 'key-z', 'x': 'key-x', 'c': 'key-c', 'v': 'key-v', 'b': 'key-b',
        'n': 'key-n', 'm': 'key-m',
        ' ': 'key-space'
    };

    // Preload Audio Elements to minimize latency
    const audioPool = {};
    switches.forEach(sw => {
        audioPool[sw] = [];
        // Pre-create 10 Audio instances per switch type for polyphony
        for (let i = 0; i < 10; i++) {
            const audio = new Audio(`assets/sounds/${sw}-01.wav`);
            audio.preload = 'auto';
            audioPool[sw].push(audio);
        }
    });

    let poolCursors = {
        blue: 0,
        brown: 0,
        red: 0,
        thock: 0
    };

    // Play switch sound using preloaded pool
    function triggerSound(switchType) {
        const pool = audioPool[switchType];
        if (!pool) return;
        
        const cursor = poolCursors[switchType];
        const audio = pool[cursor];
        
        if (audio) {
            // Reset and play immediately
            audio.currentTime = 0;
            audio.volume = 0.72;
            audio.play().catch(err => {
                // Browsers block autoplay until user gesture
                console.log("Audio play blocked by browser. Await user interaction.", err);
            });
        }
        
        // Rotate pool cursor
        poolCursors[switchType] = (cursor + 1) % pool.length;
    }

    // Toggle switch selection
    function selectSwitch(switchType) {
        if (!switches.includes(switchType)) return;
        activeSwitch = switchType;

        // 1. Update body theme class
        document.body.className = `theme-${activeSwitch}`;

        // 2. Update Web Demo Tab buttons
        document.querySelectorAll('.switch-tab').forEach(tab => {
            if (tab.dataset.switch === activeSwitch) {
                tab.classList.add('active');
            } else {
                tab.classList.remove('active');
            }
        });

        // 3. Update Floating App Mockup Selected State
        document.querySelectorAll('.profile-row').forEach(row => {
            if (row.dataset.switch === activeSwitch) {
                row.classList.add('selected');
            } else {
                row.classList.remove('selected');
            }
        });

        // 4. Update floating app mockup status dot color
        const dot = document.querySelector('.mockup-controls .dot');
        if (dot) {
            dot.style.setProperty('--accent-active', `var(--accent-${activeSwitch})`);
        }

        // Trigger a test click
        triggerSound(activeSwitch);
    }

    // Bind Web Demo Tabs click
    document.querySelectorAll('.switch-tab').forEach(tab => {
        tab.addEventListener('click', () => {
            selectSwitch(tab.dataset.switch);
        });
    });

    // Bind Floating Mockup Rows click
    document.querySelectorAll('.profile-row').forEach(row => {
        row.addEventListener('click', () => {
            selectSwitch(row.dataset.switch);
        });
    });

    // Animate and play virtual key
    function triggerVirtualKey(keyId) {
        const keyEl = document.getElementById(keyId);
        if (!keyEl) return;

        // Flash key element
        keyEl.classList.add('active');
        setTimeout(() => {
            keyEl.classList.remove('active');
        }, 90);

        // Play active profile sound
        triggerSound(activeSwitch);
    }

    // Bind physical keydown events
    window.addEventListener('keydown', (e) => {
        // Prevent typing shortcuts triggering sound if user is typing inside code boxes or input fields
        if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA' || e.target.isContentEditable) {
            return;
        }

        const char = e.key.toLowerCase();
        if (keyMap[char]) {
            // Prevent space default behavior (scrolling page) when focusing playground
            if (char === ' ') {
                const focusedOnPlayground = e.target.closest('.playground');
                if (focusedOnPlayground) {
                    e.preventDefault();
                }
            }
            triggerVirtualKey(keyMap[char]);
        }
    });

    // Bind mouse/touch clicks on virtual keyboard keys
    document.querySelectorAll('.key').forEach(keyEl => {
        keyEl.addEventListener('mousedown', () => {
            triggerVirtualKey(keyEl.id);
        });
    });

    // Copy to Clipboard buttons
    document.querySelectorAll('.copy-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            const targetId = btn.dataset.target;
            const codeEl = document.getElementById(targetId);
            if (!codeEl) return;

            // Copy text
            navigator.clipboard.writeText(codeEl.innerText).then(() => {
                const originalText = btn.innerText;
                btn.innerText = '복사 완료!';
                btn.classList.add('copied');

                setTimeout(() => {
                    btn.innerText = originalText;
                    btn.classList.remove('copied');
                }, 2000);
            }).catch(err => {
                console.error("Could not copy text: ", err);
            });
        });
    });
});
