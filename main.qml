// Fireworks. One clock drives four overlapping shells. The GPU reconstructs
// each trail from the star's flight, so there is no particle history to store.
//
// To add an effect: append a row to `effects`, then give its number a shape in
// the shader family named by its `set`.
import QtQuick 2.4
import Eos.Window 0.1

WebOSWindow {
    id: win
    width: 1920
    height: 1080
    windowType: "_WEBOS_WINDOW_TYPE_SCREENSAVER"
    appId: "com.webos.app.screensaver"
    title: "Screen Saver"
    visible: true
    color: "black"

    property int level: __TVWEB_LEVEL__
    property real seed: Math.random() * 256
    property real elapsed: 0
    NumberAnimation on elapsed { from: 0; to: 409.6; duration: 409600; loops: Animation.Infinite }

    // Laser clock. The two drift periods share no common multiple worth waiting
    // for, so the path keeps shifting and no pixel is lit for long.
    property bool showClock: true
    property bool clock24: true
    property string clockText: "    "
    property real driftX: 0
    property real driftY: 0
    property real hueTurn: 0
    NumberAnimation on driftX { from: 0; to: 2*Math.PI; duration: 173000; loops: Animation.Infinite }
    NumberAnimation on driftY { from: 0; to: 2*Math.PI; duration: 127000; loops: Animation.Infinite }
    NumberAnimation on hueTurn { from: 0; to: 1; duration: 80000; loops: Animation.Infinite }
    Timer {
        interval: 500
        repeat: true
        triggeredOnStart: true
        running: win.showClock
        onTriggered: win.clockText = win.readClock(new Date())
    }
    function readClock(now) {
        var h = now.getHours()
        var m = now.getMinutes()
        if (!clock24) h = h % 12 || 12
        var hours = h < 10 ? (clock24 ? "0" : " ") + h : "" + h
        return hours + (m < 10 ? "0" : "") + m
    }

    // Parameters stay fixed from lift to burnout, including across the clock wrap.
    function noise(n) {
        var v = Math.sin(n * 137.493 + seed) * 43758.545
        return v - Math.floor(v)
    }

    property var offsets: [1.95, 0.34, 4.87, 3.95]
    // Set to a row number of `effects` to fire only that one. -1 plays them all.
    property int solo: -1

    // set    which programs draw it: 0 classic, 1 aerial, 2 ground,
    //        3 trick, 4 figure
    // ends   seconds after the burst when the last spark is out. Keep below 4.6,
    //        the shortest gap before a slot is reused.
    // size   scale of the shell        lift  1 when a shell climbs to the burst
    // tail   0 thin riser, 1 full rising tail         smoke 1 for flash and haze
    // dense  1 draws a second set of strands
    // hues   colours that suit it, otherwise a pair is dealt from `palettes`
    // shape  star life, trail length (s), air drag, falling speed (radii/s)
    // look   trail width, head size, trail brightness, glitter
    // shed   first ember (s), shedding period, ember life, ember size.
    //        A size of 0 means no embers.
    property var effects: [
        { name: "Peony",         set: 0, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1 },
        { name: "Rings",         set: 0, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1 },
        { name: "Hanging branch", set: 0, ends: 4.2, size: 1.0, lift: 1, tail: 0, smoke: 1, hues: ["#ffb34e"] },
        { name: "Spokes",        set: 0, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1 },
        { name: "Brocade",       set: 1, ends: 4.4, size: 1.05, lift: 1, tail: 0.6, smoke: 1, hues: ["#ffbe5c","#ffbe5c","#dfe6ff","#ffa58c","#d8f08a"],
          shape: [3.8,1.75,2.1,0.34], look: [1.25,0.75,1.25,1.0], shed: [0.5,2.6,1.1,5.0] },
        { name: "Chrysanthemum", set: 1, ends: 3.2, size: 1.05, lift: 1, tail: 0, smoke: 1,
          shape: [2.7,1.35,1.9,0.10], look: [1.15,0.95,1.35,0.0], shed: [0.9,1.2,0.7,3.2] },
        { name: "Pearls",        set: 2, ends: 4.5, size: 1.0, lift: 0, tail: 0, smoke: 0,
          shape: [1.9,0.13,1.0,0.0], look: [1.0,1.0,0.5,0.0], shed: [0,0,0,0] },
        { name: "Dragon eggs",   set: 1, ends: 3.2, size: 0.95, lift: 1, tail: 0, smoke: 1,
          shape: [2.8,0.45,1.5,0.16], look: [0.8,0.6,0.5,0.0], shed: [0,0.6,0.20,15.0] },
        { name: "Waterfall",     set: 2, dense: 1, ends: 4.5, size: 1.0, lift: 0, tail: 0, smoke: 0, hues: ["#ffb04a","#ffb04a","#7fb8ff","#ff6fb0","#5ff0b0","#b48aff"],
          shape: [1.5,0.62,0.0,0.0], look: [1.15,0.9,1.9,0.0], shed: [0,3.0,1.35,7.0] },
        { name: "Pistil",        set: 1, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1,
          shape: [2.5,0.5,1.9,0.12], look: [1.0,1.15,0.8,0.0], shed: [0,0,0,0] },
        { name: "Rising tail",   set: 1, ends: 3.7, size: 1.0, lift: 1, tail: 1, smoke: 1, hues: ["#ffb650","#ffb650","#ff7a5c","#a8f06a","#8fd0ff"],
          shape: [3.0,1.3,1.7,0.42], look: [1.9,1.2,1.0,0.5], shed: [0.2,2.0,1.0,4.8] },
        { name: "Strobe",        set: 1, ends: 4.5, size: 0.95, lift: 1, tail: 0, smoke: 1, hues: ["#e4ecff","#e4ecff","#ff5a5a","#6bff8e","#ffd45c","#7fa8ff"],
          shape: [3.9,0.35,2.4,0.10], look: [0.7,1.0,0.35,0.0], shed: [0,0,0,0] },
        { name: "Tourbillion",   set: 2, ends: 3.9, size: 1.0, lift: 1, tail: 0, smoke: 1, hues: ["#ffa03c","#ffa03c","#5cc8ff","#ff5fa8","#7dff9a"],
          shape: [3.3,1.0,1.15,0.0], look: [1.15,1.2,1.35,0.0], shed: [0.15,2.9,0.75,6.5] },
        { name: "Willow",        set: 1, ends: 4.6, size: 0.95, lift: 1, tail: 0.3, smoke: 1, hues: ["#ffb850","#ffb850","#b98cff","#66e0c0","#ff8f7a"],
          shape: [4.0,2.3,2.3,0.52], look: [0.85,0.45,1.15,0.35], shed: [0.8,2.6,0.9,3.6] },
        { name: "Crossette",     set: 3, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1,
          shape: [2.3,0.75,1.7,0.12], look: [1.35,1.2,1.3,0.0], shed: [0,0,0,0] },
        { name: "Heart",         set: 3, ends: 3.6, size: 0.95, lift: 1, tail: 0, smoke: 1,
          hues: ["#ff3d6e","#ff5fae","#ff4a4a","#d86bff"],
          shape: [3.0,0.38,2.3,0.09], look: [1.0,1.25,0.8,0.0], shed: [1.0,1.4,0.8,3.6] },
        { name: "Rainbow",       set: 3, ends: 3.5, size: 1.05, lift: 1, tail: 0, smoke: 1, hues: ["#ffffff"],
          shape: [2.9,0.95,1.9,0.12], look: [1.2,1.1,1.25,0.0], shed: [0.7,1.5,0.8,3.6] },
        { name: "Fish",          set: 3, ends: 4.2, size: 0.95, lift: 1, tail: 0, smoke: 1,
          shape: [3.5,0.36,2.6,0.05], look: [1.2,0.95,1.3,0.0], shed: [0,0,0,0] },
        { name: "Ghost",         set: 3, ends: 4.3, size: 1.05, lift: 1, tail: 0, smoke: 1,
          shape: [3.7,0.22,2.4,0.05], look: [1.0,1.4,0.5,0.0], shed: [0,0,0,0] },
        { name: "Pinwheel",      set: 4, ends: 4.0, size: 1.1, lift: 1, tail: 0, smoke: 1,
          shape: [1.95,0.42,1.0,0.30], look: [1.35,1.1,1.3,0.3], shed: [0.3,2.2,0.8,3.8] },
        { name: "Jellyfish",     set: 4, ends: 3.8, size: 1.0, lift: 1, tail: 0, smoke: 1,
          shape: [3.0,1.50,2.2,0.17], look: [1.25,1.15,1.35,0.5], shed: [0.6,2.0,0.9,4.0] },
        { name: "Crossed rings", set: 4, ends: 3.2, size: 1.05, lift: 1, tail: 0, smoke: 1,
          shape: [2.6,0.40,1.9,0.24], look: [1.1,1.35,1.0,0.2], shed: [0.6,1.6,0.8,3.6] },
        { name: "Peacock",       set: 4, ends: 4.0, size: 1.0, lift: 0, tail: 0, smoke: 0,
          hues: ["#2fe0b0","#4fa8ff","#c8f04a","#ff8a3c"],
          shape: [3.4,1.25,1.75,0.0], look: [1.1,1.5,0.95,0.6], shed: [0.4,1.8,0.9,3.8] },
        { name: "Mine",          set: 4, ends: 4.0, size: 1.0, lift: 0, tail: 0, smoke: 1,
          shape: [2.7,0.75,1.55,0.0], look: [1.45,1.15,1.35,0.4], shed: [0.1,2.2,1.0,4.6] }
    ]

    // Deal like a shuffled deck: all `size` cards appear before any comes round
    // again. Steps with no factor in common with `size` keep the deal complete.
    function deal(shot, size, salt) {
        var hand = Math.floor(shot/size)
        var step = Math.floor(noise(hand+salt)*size)
        while (common(step,size) !== 1) step = (step+1) % size
        return (Math.floor(noise(hand+salt+28)*size) + step*(shot%size)) % size
    }
    function common(a, b) { return b ? common(b,a%b) : a }
    function vec(list) {
        return list ? Qt.vector4d(list[0],list[1],list[2],list[3]) : Qt.vector4d(0,0,0,0)
    }

    // Shell colour, then a companion for its centre or second change.
    property var palettes: [
        ["#ff3b3b","#ffe08a"], ["#ff5a36","#59d8ff"], ["#ff7f2a","#7a6bff"], ["#ffa22e","#ff4f9a"],
        ["#ffc53d","#5f8dff"], ["#ffe34d","#ff5c5c"], ["#e6ff4d","#b45cff"], ["#a8ff3e","#ff6ec7"],
        ["#5cff5c","#ffd24a"], ["#2dff8f","#ff7a4a"], ["#2affc6","#c77dff"], ["#38f0ff","#ffb03a"],
        ["#3cc4ff","#fff2b0"], ["#4c97ff","#ffa14d"], ["#5a6cff","#6bffd0"], ["#7d5cff","#d7ff5c"],
        ["#a45cff","#4dffb5"], ["#cf5cff","#ffcf5a"], ["#ff5cf4","#5ce1ff"], ["#ff4fb0","#a5ff6b"],
        ["#ff4a7d","#8ec5ff"], ["#ffb3a1","#4fd6c8"], ["#c9b8ff","#ff8fb8"], ["#f2f6ff","#ff4545"]
    ]

    property string physics: "
        uniform highp mat4 qt_Matrix;
        attribute highp vec4 qt_Vertex;
        attribute highp vec2 qt_MultiTexCoord0;
        uniform highp float age;
        uniform highp float radius;
        uniform highp float seed;
        uniform highp float kind;
        uniform highp vec2 origin;
        uniform lowp vec4 outer;
        uniform lowp vec4 inner;
        varying mediump vec4 spark;
        varying mediump vec3 tint;
        const float tau = 6.2831853;

        vec3 sphere(float i, float n) {
            float z = 1.0 - 2.0 * (i + 0.5) / n;
            float a = 2.399963 * i + seed;
            float r = sqrt(max(0.0, 1.0 - z*z));
            return vec3(r*cos(a),r*sin(a),z);
        }

        vec3 velocity(float id, vec3 hash) {
            // A peony with a second sphere inside it.
            bool core = id >= 108.0;
            vec3 v = core ? sphere(id-108.0,36.0)*0.46 : sphere(id,108.0);
            tint = core ? inner.rgb : outer.rgb;
            if (kind == 1.0) {
                // Two inclined rings surround a small central burst.
                if (!core) {
                    float ring = floor(id/54.0);
                    float a = (id - ring*54.0)*tau/54.0;
                    float tilt = 0.44 + 0.42*ring;
                    v = vec3(cos(a),sin(a)*sin(tilt),sin(a)*cos(tilt))*(1.1-0.26*ring);
                    tint = mix(outer.rgb,inner.rgb,ring);
                }
            } else if (kind == 2.0) {
                // Long hanging willow branches.
                v = sphere(id,144.0) * (0.62+0.48*hash.z);
                v.y -= 0.17;
                tint = mix(vec3(1.0,0.39,0.065),vec3(1.0,0.88,0.46),hash.x);
            } else if (kind == 3.0) {
                // Twelve brocade spokes, each with its own spray of stars.
                v = sphere(floor(id/12.0),12.0) + (hash-0.5)*0.16;
                tint = mix(outer.rgb,vec3(1.0,0.72,0.27),hash.y);
            }
            float roll = kind == 2.0 ? 0.0 : seed * 0.71;
            v.xy = mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*v.xy;
            return v * (0.96 + 0.08*hash.y);
        }

        vec2 position(vec3 v, float t, vec3 hash) {
            float d = 1.0 - exp(-1.72*t);
            vec3 p = v*d;
            if (kind == 3.0) {
                float split = max(0.0,t-0.77-hash.x*0.15);
                p += sphere(floor(hash.z*36.0),36.0) * (1.0-exp(-3.4*split))*0.29;
            }
            p.x += 0.055*t*t*sin(seed) + 0.012*t*sin(5.0*t+hash.y*tau);
            p.y += (kind == 2.0 ? 0.14 : 0.085)*t*t - 0.09*t;
            return origin + radius * p.xy / (1.0 - 0.28*p.z);
        }

    "

    property string flight: physics + "
        void main() {
            // Each strand is a triangle strip with coincident vertices at
            // both ends. The two triangles linking it to the next have no area.
            float row = floor(qt_MultiTexCoord0.y * 2303.0 + 0.5);
            float id = floor(row / 16.0);
            float part = mod(row,16.0);
            float side = 2.0*qt_MultiTexCoord0.x - 1.0;
            if (part == 0.0 || part == 11.0 || part == 12.0 || part == 15.0) side = 0.0;
            vec3 hash = fract(sin(vec3(8.721,5.873,12.58)*(id+seed))*1943.3);
            vec3 v = velocity(id, hash);
            bool head = part >= 12.0;
            float life = (kind == 2.0 ? 3.45 : 2.34)*(0.66+hash.y*0.43);
            if (age > life+0.39) {
                gl_Position = vec4(-2.0,-2.0,0.0,1.0);
                return;
            }
            float span = kind == 2.0 ? 1.54 : (kind == 1.0 ? 0.55 : 1.18);
            float u = head ? 1.0 : clamp((part-1.0)/9.0,0.0,1.0);
            float t = age - (1.0-u)*min(age,span);
            vec2 p = position(v,t,hash);
            float energy = 1.0-smoothstep(life*0.52,life+0.39,age);
            if (kind == 3.0) {
                float breakLight = 1.0-smoothstep(0.0,0.21,abs(age-0.77-hash.x*0.15));
                tint = mix(tint,vec3(1.0,0.95,0.72),breakLight);
                energy *= 0.72 + 0.65*breakLight;
            }
            float depth = 1.0 + 0.34*v.z;
            float bright = 0.65+0.35*hash.x;
            tint = mix(tint,vec3(1.0,0.78,0.42),smoothstep(life*0.52,life,t));
            if (head) {
                float y = clamp(part-13.0,0.0,1.0)*2.0-1.0;
                float pulse = sin(t*(15.0+hash.x*18.0)+hash.z*tau);
                float size = (7.6+5.9*hash.x)*depth*(0.58+0.42*energy);
                p += vec2(side,y)*size;
                spark = vec4(side,y,energy*bright*(0.84+0.33*pulse),-1.0);
            } else {
                vec2 tangent = position(v,t+0.018,hash)-p;
                vec2 normal = vec2(-tangent.y,tangent.x)*inversesqrt(dot(tangent,tangent)+0.0001);
                p += normal*side*(1.6+1.95*u)*depth;
                spark = vec4(side,u,energy*bright*(0.24+0.76*u)*u, t*31.0+hash.x*13.0);
            }
            gl_Position = qt_Matrix * vec4(p,0.0,1.0);
        }
    "

    // Hot fragments shed from the main stars decelerate and drift away.
    // Draw only their small quads. No full-screen blur or feedback buffer.
    property string embers: physics + "
        void main() {
            float row = floor(qt_MultiTexCoord0.y*1727.0+0.5);
            float n = floor(row/4.0);
            float part = mod(row,4.0);
            vec2 uv = vec2(qt_MultiTexCoord0.x,part-1.0)*2.0-1.0;
            if (part < 0.5 || part > 2.5) uv = vec2(0.0);
            float id = mod(n,144.0);
            vec3 hash = fract(sin(vec3(8.721,5.873,12.58)*(id+seed))*1943.3);
            vec3 v = velocity(id,hash);
            vec3 drift = fract(sin(vec3(17.523,3.943,7.172)*(n+seed))*2941.3);
            float birth = (0.08+1.6*drift.x)*(kind == 2.0 ? 1.42 : 1.0);
            float t = age-birth;
            if (t < 0.0 || t >= 1.2) {
                gl_Position = vec4(-2.0,-2.0,0.0,1.0);
                return;
            }
            vec2 p = position(v,birth,hash);
            p += (drift.yz-0.5)*(90.0*t) + vec2(0.0,61.0*t*t);
            float glint = 0.5+0.5*cos(26.0*t+drift.y*31.0);
            float glow = (1.0-smoothstep(0.0,1.2,t))*(0.33+0.94*glint*glint);
            tint = mix(tint,vec3(1.0,0.72,0.29),0.5);
            spark = vec4(uv,glow,-1.0);
            gl_Position = qt_Matrix * vec4(p+uv*(4.6+4.5*drift.x),0.0,1.0);
        }
    "

    // Shared by the two newer families. The numbers that differ from effect to
    // effect arrive as uniforms, leaving only the real differences as branches.
    property string stage: "
        uniform highp mat4 qt_Matrix;
        attribute highp vec4 qt_Vertex;
        attribute highp vec2 qt_MultiTexCoord0;
        uniform highp float age;
        uniform highp float radius;
        uniform highp float seed;
        uniform highp float kind;
        uniform highp vec2 origin;
        uniform highp vec4 shape;
        uniform highp vec4 look;
        uniform highp vec4 shed;
        uniform lowp vec4 outer;
        uniform lowp vec4 inner;
        varying mediump vec4 spark;
        varying mediump vec3 tint;
        const float tau = 6.2831853;

        vec3 sphere(float i, float n) {
            float z = 1.0 - 2.0 * (i + 0.5) / n;
            float a = 2.399963 * i + seed;
            float r = sqrt(max(0.0, 1.0 - z*z));
            return vec3(r*cos(a),r*sin(a),z);
        }
        vec3 dice(float n) {
            return fract(sin(vec3(8.721,5.873,12.58)*(n+seed))*1943.3);
        }
        vec3 dice2(float n) {
            return fract(sin(vec3(17.523,3.943,7.172)*(n+seed))*2941.3);
        }
        void hide() {
            tint = vec3(0.0);
            spark = vec4(0.0);
            gl_Position = vec4(-2.0,-2.0,0.0,1.0);
        }
    "

    // Brocade 4, chrysanthemum 5, dragon eggs 7, pistil 9, rising tail 10,
    // strobe 11, willow 13.
    property string aerial: stage + "
        // Four strands travel as one egg until it cracks.
        float cell(float id) { return kind == 7.0 ? floor(id/4.0) : id; }
        float crack(vec3 hash) { return 0.95 + 0.95*hash.x; }

        vec3 star(float id, vec3 hash) {
            vec3 v = sphere(id,144.0);
            tint = outer.rgb;
            if (kind == 4.0) {
                v *= 0.92 + 0.12*hash.z;
                tint = mix(outer.rgb*0.86,mix(outer.rgb,vec3(1.0),0.28),hash.x);
            } else if (kind == 7.0) {
                v = sphere(floor(id/4.0),36.0)*(0.62+0.42*hash.z);
            } else if (kind == 9.0) {
                // Three nested spheres, brightest at the heart.
                if (id >= 112.0) {
                    v = sphere(id-112.0,32.0)*0.27;
                    tint = vec3(1.0,0.96,0.86);
                } else if (id >= 72.0) {
                    v = sphere(id-72.0,40.0)*0.58;
                    tint = inner.rgb;
                } else {
                    v = sphere(id,72.0)*1.05;
                }
            } else if (kind == 10.0) {
                // Palm fronds: a few heavy comets, each a tight bundle.
                v = sphere(floor(id/9.0),16.0) + (hash-0.5)*0.13;
                v.y -= 0.16;
                tint = mix(outer.rgb*0.88,mix(outer.rgb,vec3(1.0),0.25),hash.y);
            } else if (kind == 11.0) {
                v *= 0.34 + 0.74*hash.z;
            } else if (kind == 13.0) {
                v *= 0.50 + 0.50*hash.z;
                v.y -= 0.22;
            }
            return v;
        }

        vec2 position(vec3 v, float id, float t, vec3 hash) {
            // Air drag stops the burst, then each star sinks at a steady speed.
            float d = 1.0 - exp(-shape.z*t);
            vec3 p = v*d;
            if (kind == 7.0) {
                vec3 spit = dice(id+200.0);
                float a = 1.5708*mod(id,4.0) + hash.z*tau + 1.3*spit.x;
                p.xy += vec2(cos(a),sin(a))*(0.05+0.13*spit.y)*(1.0-exp(-7.0*max(0.0,t-crack(hash))));
            }
            p.x += 0.035*t*t*sin(seed) + 0.010*t*sin(4.0*t+hash.y*tau);
            p.y += shape.w*(t-d/shape.z);
            return origin + radius*p.xy/(1.0-0.28*p.z);
        }
    "

    property string aerialFlight: aerial + "
        void main() {
            // Same strand layout as `flight`.
            float row = floor(qt_MultiTexCoord0.y*2303.0+0.5);
            float id = floor(row/16.0);
            float part = mod(row,16.0);
            float side = 2.0*qt_MultiTexCoord0.x-1.0;
            if (part == 0.0 || part == 11.0 || part == 12.0 || part == 15.0) side = 0.0;
            vec3 hash = dice(cell(id));
            vec3 v = star(id,hash);
            float life = shape.x*(0.74+0.30*hash.y);
            if (age > life+0.39) { hide(); return; }
            bool head = part >= 12.0;
            float u = head ? 1.0 : clamp((part-1.0)/9.0,0.0,1.0);
            float t = age-(1.0-u)*min(age,shape.y);
            float energy = 1.0-smoothstep(life*0.55,life+0.39,age);
            float lit = energy*(0.84+0.33*sin(t*(15.0+hash.x*18.0)+hash.z*tau));
            float grow = 1.0;
            if (kind == 5.0) {
                // Every petal changes colour together, through a white flash.
                float turn = t-1.0-0.07*hash.x;
                tint = mix(outer.rgb,inner.rgb,smoothstep(-0.05,0.08,turn));
                tint = mix(vec3(1.0),tint,smoothstep(0.0,0.15,abs(turn)));
            } else if (kind == 7.0) {
                // A dull egg, then a short spit of four sparks.
                float since = age-crack(hash);
                if (since > 0.0) {
                    t = max(t,crack(hash));
                    energy = 1.5*(1.0-smoothstep(0.05,0.50,since));
                    tint = vec3(1.0,0.88,0.62);
                } else {
                    energy = 0.34;
                }
                lit = energy;
            } else if (kind == 11.0) {
                // Each star keeps its own beat: a hard flash, then nearly dark.
                float beat = fract(age*(2.6+2.4*hash.x)+hash.z);
                float flash = smoothstep(0.0,0.05,beat)*(1.0-smoothstep(0.17,0.32,beat));
                flash *= smoothstep(0.45,0.80,age);
                grow = 0.55+1.35*flash;
                lit = energy*(0.16+1.75*flash);
                energy *= 1.0-smoothstep(0.35,0.95,age);
            } else if (kind == 13.0) {
                // Coloured tips over charcoal that cools to deep red.
                tint = mix(vec3(0.95,0.27,0.05),outer.rgb,u*(1.0-0.30*age/life));
            }
            vec2 p = position(v,id,t,hash);
            float depth = 1.0+0.34*v.z;
            float bright = 0.65+0.35*hash.x;
            if (head) {
                float y = clamp(part-13.0,0.0,1.0)*2.0-1.0;
                p += vec2(side,y)*look.y*grow*(7.6+5.9*hash.x)*depth*(0.58+0.42*min(energy+lit,1.0));
                spark = vec4(side,y,lit*bright,-1.0);
            } else {
                vec2 tangent = position(v,id,t+0.018,hash)-p;
                vec2 normal = vec2(-tangent.y,tangent.x)*inversesqrt(dot(tangent,tangent)+0.0001);
                p += normal*side*look.x*(1.6+1.95*u)*depth;
                // Glitter makes the dust flare at random as it hangs.
                float flare = fract(sin(id*12.99+part*78.23+floor(age*14.0)*3.17)*437.5);
                float glitter = mix(1.0,0.45+1.7*flare*flare,look.w);
                // Count dust from the trail's own start to keep mediump accurate.
                float dust = t*26.0-floor(max(0.0,age-shape.y)*26.0)+hash.x*5.0;
                spark = vec4(side,u,look.z*energy*bright*glitter*(0.24+0.76*u)*u,dust);
            }
            gl_Position = qt_Matrix*vec4(p,0.0,1.0);
        }
    "

    property string aerialEmbers: aerial + "
        void main() {
            float row = floor(qt_MultiTexCoord0.y*1727.0+0.5);
            float n = floor(row/4.0);
            float part = mod(row,4.0);
            vec2 uv = vec2(qt_MultiTexCoord0.x,clamp(part-1.0,0.0,1.0))*2.0-1.0;
            if (part < 0.5 || part > 2.5) uv.x = 0.0;
            float id = mod(n,144.0);
            vec3 hash = dice(cell(id));
            vec3 drift = dice2(n);
            vec3 v = star(id,hash);
            bool egg = kind == 7.0;
            float shedAt = egg ? crack(hash) : shed.x+shed.y*drift.x;
            float birth = egg ? shedAt+shed.y*drift.x*drift.x : shedAt;
            float t = (age-birth)/shed.z;
            if (t < 0.0 || t >= 1.0 || birth > shape.x*(0.74+0.30*hash.y)) { hide(); return; }
            vec2 p = position(v,id,shedAt,hash);
            float glow;
            float size = shed.w*(0.6+0.7*drift.y);
            if (egg) {
                // A dozen separate pops scattered round every egg.
                float a = drift.y*tau;
                p += vec2(cos(a),sin(a))*radius*0.17*sqrt(drift.z);
                glow = 1.7*(1.0-t)*(1.0-t);
                size *= 0.6+0.6*t;
                tint = mix(vec3(1.0,0.97,0.88),vec3(1.0,0.66,0.24),t);
            } else {
                float s = t*shed.z;
                p += (drift.yz-0.5)*70.0*s + vec2(0.0,55.0*s*s);
                float glint = 0.5+0.5*cos(26.0*s+drift.y*31.0);
                glow = (1.0-smoothstep(0.0,1.0,t))*(0.28+0.95*glint*glint);
                tint = mix(tint,vec3(1.0,0.76,0.36),0.5);
            }
            spark = vec4(uv,glow,-1.0);
            gl_Position = qt_Matrix*vec4(p+uv*size,0.0,1.0);
        }
    "

    // Pearls 6, waterfall 8, tourbillion 12.
    property string ground: stage + "
        // Pearls fly from a mortar below the screen, slowing towards the top.
        vec2 pearl(float id, float t) {
            float volley = floor(id/9.0);
            float a = (mod(id,9.0)-4.0)*0.125 + (mod(volley,2.0)-0.5)*0.06;
            float reach = 1180.0*(1.0-exp(-1.25*t))*(0.94+0.0002*radius);
            return vec2(origin.x+sin(a)*reach,1110.0-cos(a)*reach+95.0*t*t);
        }

        // x runs from 0 to 1 along the wire.
        vec2 fall(float x, float t, vec3 hash) {
            float sway = (hash.y-0.5)*46.0*t + 9.0*sin(3.0*t+hash.z*tau);
            // The wire hangs just above the screen and overlaps both sides.
            return vec2(960.0+(x-0.5)*1990.0+sway,
                        -24.0+(130.0+110.0*hash.x)*t+270.0*t*t);
        }

        // Eight spinners fly out and climb while each one draws a twin helix.
        vec2 spinner(float s, float jet, float t, float lag) {
            vec3 h = dice2(s+3.0);
            float a = (s+0.5*h.x)*tau/8.0;
            float d = 1.0-exp(-shape.z*t);
            vec2 c = vec2(cos(a),0.72*sin(a))*d*(0.84+0.30*h.y);
            c.y += 0.040*t*t-0.13*t;
            float turn = (h.z > 0.5 ? 1.0 : -1.0)*(13.0*t+1.1*t*t)+jet*3.14159+h.y*tau;
            float wide = 0.105*smoothstep(0.0,0.5,t)*(1.0+1.1*lag);
            c += wide*vec2(cos(turn),0.62*sin(turn)) + vec2(0.0,0.10*lag*lag);
            return origin+radius*c;
        }
    "

    property string groundFlight: ground + "
        void main() {
            float row = floor(qt_MultiTexCoord0.y*2303.0+0.5);
            float id = floor(row/16.0);
            float part = mod(row,16.0);
            float side = 2.0*qt_MultiTexCoord0.x-1.0;
            if (part == 0.0 || part == 11.0 || part == 12.0 || part == 15.0) side = 0.0;
            bool head = part >= 12.0;
            float u = head ? 1.0 : clamp((part-1.0)/9.0,0.0,1.0);
            vec3 hash = dice(id);
            vec2 p;
            vec2 ahead;
            float width;
            float size;
            float trail;
            float lit;
            float dust;
            if (kind == 6.0) {
                float volley = floor(id/9.0);
                float order = mod(id,9.0);
                if (mod(volley,2.0) > 0.5) order = 8.0-order;
                float since = age-volley*0.155-order*0.022;
                if (since < 0.0 || since > shape.x) { hide(); return; }
                float t = since-(1.0-u)*min(since,shape.y);
                p = pearl(id,t);
                ahead = pearl(id,t+0.018);
                tint = mod(volley,2.0) > 0.5 ? inner.rgb : outer.rgb;
                float energy = 1.0-smoothstep(shape.x*0.62,shape.x,since);
                size = 15.0+3.0*hash.x;
                lit = 1.25*energy;
                width = 1.5+3.5*u;
                trail = 0.4*energy*u*u;
                dust = 0.0;
            } else if (kind == 8.0) {
                // Each strand falls, then relights at the wire until the fuse
                // that crossed it has burned out.
                float x = id/143.0;
                float period = shape.x*(0.84+0.16*hash.x);
                float since = age-0.75*abs(x-0.5)-1.2*hash.y;
                float lap = floor(since/period);
                float t = since-lap*period;
                if (since < 0.0 || age-t > 3.0) { hide(); return; }
                hash = dice2(id+lap*17.0);
                x += (hash.x-0.5)*0.03;
                float s = t-(1.0-u)*min(t,shape.y);
                p = fall(x,s,hash);
                ahead = fall(x,s+0.018,hash);
                float fade = 1.0-smoothstep(period*0.5,period,t);
                tint = mix(vec3(1.0,0.97,0.92),outer.rgb,smoothstep(0.05,0.75,s));
                size = 6.0+5.0*(1.0-smoothstep(0.0,0.25,t));
                lit = fade*(0.6+0.4*sin(t*40.0+hash.z*tau));
                width = 1.3+1.9*u;
                trail = fade*(0.55+0.45*hash.z)*(0.25+0.75*u)*u*1.15;
                dust = s*24.0+hash.x*5.0;
            } else {
                // Nine strands laid end to end give each jet a smooth coil.
                float s = floor(id/18.0);
                float jet = floor(mod(id,18.0)/9.0);
                float back = mod(id,9.0)+1.0-u;
                float lag = back/9.0;
                float t = age-lag*shape.y;
                float life = shape.x*(0.80+0.20*dice2(s+3.0).x);
                if (age > life+0.5 || (head && back > 0.5)) { hide(); return; }
                t = max(t,0.0);
                p = spinner(s,jet,t,lag);
                ahead = spinner(s,jet,t+0.012,lag-0.012/shape.y);
                float energy = 1.0-smoothstep(life-0.35,life+0.5,age);
                tint = mix(vec3(1.0,0.98,0.93),outer.rgb,smoothstep(0.05,0.6,lag));
                size = 15.0;
                lit = energy*(0.85+0.25*sin(age*47.0+s));
                width = 1.5+2.4*(1.0-lag);
                trail = energy*(1.0-lag)*(1.0-0.5*lag)*1.15;
                dust = t*30.0-floor(max(0.0,age-shape.y)*30.0);
            }
            if (head) {
                float y = clamp(part-13.0,0.0,1.0)*2.0-1.0;
                p += vec2(side,y)*size*look.y;
                spark = vec4(side,y,lit,-1.0);
            } else {
                vec2 tangent = ahead-p;
                vec2 normal = vec2(-tangent.y,tangent.x)*inversesqrt(dot(tangent,tangent)+0.0001);
                p += normal*side*width*look.x;
                spark = vec4(side,u,trail*look.z,dust);
            }
            gl_Position = qt_Matrix*vec4(p,0.0,1.0);
        }
    "

    property string groundEmbers: ground + "
        void main() {
            float row = floor(qt_MultiTexCoord0.y*1727.0+0.5);
            float n = floor(row/4.0);
            float part = mod(row,4.0);
            vec2 uv = vec2(qt_MultiTexCoord0.x,clamp(part-1.0,0.0,1.0))*2.0-1.0;
            if (part < 0.5 || part > 2.5) uv.x = 0.0;
            vec3 drift = dice2(n);
            vec2 p;
            float t;
            if (kind == 8.0) {
                // Loose sparks between the strands thicken the curtain.
                float x = fract(n*0.618034);
                float since = age-0.75*abs(x-0.5)-shed.z*drift.x;
                float lap = floor(since/shed.z);
                t = since-lap*shed.z;
                if (since < 0.0 || age-t > shed.y) { hide(); return; }
                p = fall(x,t,dice(n+lap*11.0));
                tint = mix(vec3(1.0,0.96,0.90),outer.rgb,min(1.0,1.6*t/shed.z));
            } else {
                // Sparks thrown clear of the spinning jets.
                float birth = shed.x+shed.y*drift.x;
                t = age-birth;
                if (t < 0.0 || t > shed.z) { hide(); return; }
                float s = mod(n,8.0);
                float jet = floor(mod(n,16.0)/8.0);
                p = spinner(s,jet,birth,0.0);
                vec2 fling = p-spinner(s,jet+1.0,birth,0.0);
                p += fling*1.1*(1.0-exp(-2.6*t)) + (drift.yz-0.5)*30.0*t + vec2(0.0,70.0*t*t);
                tint = mix(outer.rgb,vec3(1.0,0.90,0.70),0.4);
            }
            float glint = 0.5+0.5*cos(28.0*t+drift.y*31.0);
            float glow = (1.0-smoothstep(0.2,1.0,t/shed.z))*(0.3+0.9*glint*glint);
            spark = vec4(uv,glow,-1.0);
            gl_Position = qt_Matrix*vec4(p+uv*shed.w*(0.6+0.8*drift.z),0.0,1.0);
        }
    "

    // One strand and one ember program body serve both families below. Each
    // family supplies cell, leaves, star, lifeOf, position and dress.
    property string strandMain: "
        void main() {
            // Same strand layout as `flight`.
            float row = floor(qt_MultiTexCoord0.y*2303.0+0.5);
            float id = floor(row/16.0);
            float part = mod(row,16.0);
            float side = 2.0*qt_MultiTexCoord0.x-1.0;
            if (part == 0.0 || part == 11.0 || part == 12.0 || part == 15.0) side = 0.0;
            vec3 hash = dice(cell(id));
            vec3 v = star(id,hash);
            float life = lifeOf(hash);
            if (age > life+0.39) { hide(); return; }
            bool head = part >= 12.0;
            float u = head ? 1.0 : clamp((part-1.0)/9.0,0.0,1.0);
            float t = age-(1.0-u)*min(age,shape.y);
            float energy = 1.0-smoothstep(life*0.62,life+0.39,age);
            float lit = energy*(0.88+0.24*sin(age*(15.0+hash.x*18.0)+hash.z*tau));
            float grow = 1.0;
            dress(id,v,hash,t,energy,lit,grow);
            vec2 p = position(v,id,t,hash);
            float bright = 0.70+0.30*hash.x;
            if (head) {
                float y = clamp(part-13.0,0.0,1.0)*2.0-1.0;
                p += vec2(side,y)*look.y*grow*(8.2+4.6*hash.x)*(0.58+0.42*min(energy+lit,1.0));
                spark = vec4(side,y,lit*bright,-1.0);
            } else {
                vec2 tangent = position(v,id,t+0.018,hash)-p;
                vec2 normal = vec2(-tangent.y,tangent.x)*inversesqrt(dot(tangent,tangent)+0.0001);
                p += normal*side*look.x*(1.6+1.95*u);
                float flare = fract(sin(id*12.99+part*78.23+floor(age*14.0)*3.17)*437.5);
                float glitter = mix(1.0,0.45+1.7*flare*flare,look.w);
                float dust = t*26.0-floor(max(0.0,age-shape.y)*26.0)+hash.x*5.0;
                spark = vec4(side,u,look.z*energy*bright*glitter*(0.24+0.76*u)*u,dust);
            }
            gl_Position = qt_Matrix*vec4(p,0.0,1.0);
        }
    "
    property string emberMain: "
        void main() {
            float row = floor(qt_MultiTexCoord0.y*1727.0+0.5);
            float n = floor(row/4.0);
            float part = mod(row,4.0);
            vec2 uv = vec2(qt_MultiTexCoord0.x,clamp(part-1.0,0.0,1.0))*2.0-1.0;
            if (part < 0.5 || part > 2.5) uv.x = 0.0;
            float id = mod(n,144.0);
            vec3 hash = dice(cell(id));
            vec3 drift = dice2(n);
            vec3 v = star(id,hash);
            float birth = leaves(v)+shed.x+shed.y*drift.x;
            float t = age-birth;
            if (t < 0.0 || t >= shed.z || birth > lifeOf(hash)-0.4) { hide(); return; }
            vec2 p = position(v,id,birth,hash);
            p += (drift.yz-0.5)*70.0*t + vec2(0.0,55.0*t*t);
            float glint = 0.5+0.5*cos(26.0*t+drift.y*31.0);
            float glow = (1.0-smoothstep(0.0,shed.z,t))*(0.28+0.95*glint*glint);
            tint = mix(tint,vec3(1.0,0.90,0.70),0.35);
            spark = vec4(uv,glow,-1.0);
            gl_Position = qt_Matrix*vec4(p+uv*shed.w*(0.6+0.7*drift.y),0.0,1.0);
        }
    "

    // Shells whose stars do something after the burst.
    // Crossette 14, heart 15, rainbow 16, fish 17, ghost 18.
    property string trick: stage + "
        float cell(float id) { return kind == 14.0 ? floor(id/4.0) : id; }
        float leaves(vec3 v) { return 0.0; }
        float split(vec3 hash) { return 0.72+0.10*hash.x; }
        float lifeOf(vec3 hash) { return shape.x*(0.84+0.20*hash.y); }

        vec3 star(float id, vec3 hash) {
            vec3 v = sphere(id,144.0);
            tint = outer.rgb;
            if (kind == 14.0) {
                v = sphere(floor(id/4.0),36.0)*(0.80+0.12*hash.z);
            } else if (kind == 15.0) {
                // One outline inside another, tipped a little to either side.
                bool core = id >= 92.0;
                float a = core ? (id-92.0)*tau/52.0 : id*tau/92.0;
                // Even out the spacing, which bunches up at the two points.
                a += 0.28*sin(2.0*a);
                float s = sin(a);
                v = vec3(16.0*s*s*s,-13.0*cos(a)+5.0*cos(2.0*a)+2.0*cos(3.0*a)+cos(4.0*a),0.0)/17.0;
                v *= core ? 0.56 : 1.0;
                float roll = 0.30*sin(seed);
                v.xy = mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*v.xy;
                if (core) tint = mix(outer.rgb,vec3(1.0),0.55);
            } else if (kind == 16.0) {
                // The spectrum runs round the shell, offset with depth.
                float turn = atan(v.y,v.x)/tau + 0.18*v.z + seed;
                tint = clamp(0.52+0.62*cos(tau*(turn+vec3(0.0,0.667,0.333))),0.04,1.0);
            } else if (kind == 17.0) {
                v *= 0.42;
                tint = mod(id,3.0) < 1.0 ? inner.rgb : outer.rgb;
            }
            return v;
        }

        vec2 position(vec3 v, float id, float t, vec3 hash) {
            float d = 1.0-exp(-shape.z*t);
            vec3 p = v*d;
            if (kind == 14.0) {
                float a = 1.5708*mod(id,4.0)+hash.z*1.5708;
                p.xy += vec2(cos(a),sin(a))*0.34*(1.0-exp(-2.6*max(0.0,t-split(hash))));
            } else if (kind == 17.0) {
                // Each star picks its own heading and wriggles along it.
                float s = max(0.0,t-0.38-0.25*hash.x);
                float a = hash.z*tau+0.9*sin(1.7*s+hash.y*tau)*min(s,1.0);
                vec2 way = vec2(cos(a),sin(a));
                p.xy += way*0.85*(1.0-exp(-0.75*s));
                p.xy += vec2(-way.y,way.x)*0.045*min(1.0,3.0*s)*sin(11.0*s+hash.x*tau);
            }
            p.y += shape.w*(t-d/shape.z);
            return origin+radius*p.xy/(1.0-0.28*p.z);
        }

        void dress(float id, vec3 v, vec3 hash, inout float t,
                   inout float energy, inout float lit, inout float grow) {
            if (kind == 14.0) {
                // Four strands share one path, then part at right angles.
                float since = age-split(hash);
                if (since < 0.0) {
                    energy *= 0.42;
                    lit *= 0.42;
                } else {
                    t = max(t,split(hash));
                    float pop = 1.0-smoothstep(0.0,0.18,since);
                    tint = mix(inner.rgb,vec3(1.0),pop);
                    lit *= 1.0+0.5*pop;
                }
            } else if (kind == 15.0) {
                // A double heartbeat.
                float beat = fract(age*1.15);
                float thump = exp(-60.0*(beat-0.12)*(beat-0.12))+0.7*exp(-60.0*(beat-0.38)*(beat-0.38));
                grow = 0.85+0.45*thump;
                lit *= 0.70+0.55*thump;
            } else if (kind == 18.0) {
                // The stars stay dark until a band of light sweeps over them,
                // first in one colour and then back across in the other.
                float a = seed*2.3;
                float along = dot(v.xy,vec2(cos(a),sin(a)));
                float across = dot(v.xy,vec2(-sin(a),cos(a)));
                float one = along+1.35-1.9*(age-0.45);
                float two = 1.35-across-1.9*(age-1.95);
                float first = exp(-14.0*one*one);
                float second = exp(-14.0*two*two);
                float finale = smoothstep(3.15,3.25,age)*(1.0-smoothstep(3.3,3.9,age));
                tint = mix(outer.rgb,inner.rgb,second/(first+second+0.001));
                tint = mix(tint,vec3(1.0),finale);
                float opening = 0.45*(1.0-smoothstep(0.1,0.5,age));
                float glow = first+second+opening;
                grow = 0.6+0.6*min(glow,1.0)+0.4*finale;
                lit = 0.05*energy+1.25*glow+finale*(0.7+0.5*sin(age*40.0+hash.z*tau));
                energy = glow;
            }
        }
    "

    // Bursts with a designed shape.
    // Pinwheel 19, jellyfish 20, crossed rings 21, peacock 22, mine 23.
    property string figure: stage + "
        float cell(float id) { return id; }
        // When a star leaves: the pinwheel sprays for a second as it spins, and
        // the mine fires two charges.
        float leaves(vec3 v) { return kind == 19.0 || kind == 23.0 ? v.z : 0.0; }
        float lifeOf(vec3 hash) {
            if (kind == 19.0) return shape.x+1.6;
            if (kind == 23.0) return shape.x+0.75;
            return shape.x*(kind == 21.0 || kind == 20.0 ? 0.74+0.30*hash.y : 0.92+0.10*hash.y);
        }

        vec3 star(float id, vec3 hash) {
            vec3 v = vec3(0.0);
            tint = outer.rgb;
            if (kind == 19.0) {
                // Two jets on a tumbling shell. x is the speed, y the heading
                // at the moment the star leaves, z that moment.
                float z = floor(id/2.0)/71.0*1.25;
                v = vec3(1.20+0.12*hash.x,mod(id,2.0)*tau/2.0+7.4*z+0.08*(hash.y-0.5)+seed,z);
            } else if (kind == 20.0) {
                if (id < 88.0) {
                    // Light stars blown up and out: a rim and the dome above it.
                    float a = id*tau/26.0;
                    v = id < 26.0 ? vec3(cos(a),0.10*hash.z,sin(a))
                                  : sphere(id-26.0,124.0).xzy*vec3(1.0,-0.95,1.0);
                    v *= 0.86+0.12*hash.x;
                } else {
                    // Heavy stars that barely spread before they drop.
                    float a = id*2.399963;
                    float r = 0.16+0.46*hash.x;
                    v = vec3(cos(a)*r,0.08+0.30*hash.z,sin(a)*r);
                    tint = mix(inner.rgb,vec3(1.0,0.86,0.58),0.35*hash.z);
                }
            } else if (kind == 21.0) {
                if (id < 108.0) {
                    // Rings tipped in depth and turned a third of the way round.
                    float ring = floor(id/36.0);
                    float a = mod(id,36.0)*tau/36.0;
                    float roll = ring*1.0472+seed;
                    v = vec3(cos(a),0.30*sin(a),0.95*sin(a));
                    v.xy = mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*v.xy;
                    v *= 0.95+0.10*hash.x;
                    tint = ring < 0.5 ? outer.rgb : (ring < 1.5 ? inner.rgb : mix(outer.rgb,inner.rgb,0.5)+0.18);
                } else {
                    v = sphere(id-108.0,36.0)*(0.30+0.12*hash.z);
                    tint = vec3(1.0,0.90,0.70);
                }
            } else if (kind == 22.0) {
                // x is the feather's place in the fan, y the eye along it.
                v = vec3(mod(id,36.0)/35.0*2.0-1.0,floor(id/36.0),0.0);
                tint = v.y < 0.5 ? inner.rgb : mix(outer.rgb,vec3(1.0,0.78,0.36),(v.y-1.0)*0.30);
            } else {
                // x is the lean, y the power, z the delay.
                bool second = id >= 80.0;
                float lean = (hash.x+hash.z-1.0)*(second ? 0.62 : 0.40);
                v = vec3(lean,(second ? 0.62 : 0.72)+0.42*hash.y,(second ? 0.62 : 0.0)+0.07*hash.z);
                tint = second ? inner.rgb : outer.rgb;
            }
            return v;
        }

        vec2 position(vec3 v, float id, float t, vec3 hash) {
            float d = 1.0-exp(-shape.z*t);
            vec2 p;
            if (kind == 19.0) {
                float s = max(0.0,t-v.z);
                float gone = 1.0-exp(-shape.z*s);
                p = vec2(cos(v.y),0.86*sin(v.y))*v.x*gone;
                p.y += shape.w*(s-gone/shape.z)+0.07*v.z;
            } else if (kind == 20.0) {
                // The dome hangs on the air while the tentacles fall through it.
                bool heavy = id >= 88.0;
                p = v.xy*d/(1.0-0.28*v.z*d);
                p.x += 0.030*t*t*sin(seed);
                if (heavy) p.x += 0.022*min(t,1.0)*sin(5.0*t+hash.y*tau);
                p.y += shape.w*(heavy ? 2.5+0.9*hash.y : 1.0)*(t-d/shape.z);
            } else if (kind == 21.0) {
                p = v.xy*d/(1.0-0.28*v.z*d);
                p.x += 0.035*t*t*sin(seed);
                p.y += shape.w*(t-d/shape.z);
            } else if (kind == 22.0) {
                float s = max(0.0,t-0.30*abs(v.x));
                float a = v.x*1.22+0.012*sin(3.0*t);
                float reach = 900.0*(1.0-0.16*v.y)*(1.0-0.10*v.x*v.x)*(1.0-exp(-shape.z*s));
                return vec2(origin.x+sin(a)*reach,1105.0-cos(a)*reach+26.0*s*s*(0.4+v.x*v.x));
            } else {
                // Thrown hard, slowed by the air, then falling back.
                float s = max(0.0,t-v.z);
                float gone = 1.0-exp(-shape.z*s);
                float reach = 1010.0*v.y*gone;
                return vec2(origin.x+sin(v.x)*reach*1.25,
                            1108.0-cos(v.x)*reach+250.0*(s-gone/shape.z));
            }
            return origin+radius*p;
        }

        void dress(float id, vec3 v, vec3 hash, inout float t,
                   inout float energy, inout float lit, inout float grow) {
            float since = age-leaves(v);
            if (kind == 19.0 || kind == 23.0) {
                if (since < 0.0) { energy = 0.0; lit = 0.0; }
                t = max(t,leaves(v));
                float life = shape.x*(0.74+0.30*hash.y);
                float fade = 1.0-smoothstep(life*0.55,life+0.25,since);
                energy *= fade;
                lit *= fade;
                // White hot as it leaves, then its own colour.
                tint = mix(vec3(1.0,0.96,0.86),tint,smoothstep(0.02,0.35,t-leaves(v)));
                if (kind == 19.0) tint = mix(tint,inner.rgb,smoothstep(0.85,1.10,t-leaves(v)));
            }
            if (kind == 20.0) {
                if (id < 88.0) {
                    // Short wakes keep the dome crisp, and it burns out first.
                    t = age-0.24*(age-t);
                    float fade = 1.0-smoothstep(1.35+0.5*hash.z,2.35+0.4*hash.z,age);
                    energy *= fade;
                    lit *= fade;
                } else {
                    grow = 0.75;
                }
            } else if (kind == 22.0) {
                float lag = age-0.30*abs(v.x);
                if (lag < 0.0) { energy = 0.0; lit = 0.0; }
                // The eyes open once the feathers slow down.
                float open = smoothstep(0.7,1.3,lag);
                grow = (v.y < 0.5 ? 0.6+1.0*open : 0.55+0.45*open);
                energy *= v.y < 0.5 ? 1.0 : 0.6;
            }
        }
    "

    property string trickFlight: trick + strandMain
    property string trickEmbers: trick + emberMain
    property string figureFlight: figure + strandMain
    property string figureEmbers: figure + emberMain

    property var flights: [flight,aerialFlight,groundFlight,trickFlight,figureFlight]
    property var sheddings: [embers,aerialEmbers,groundEmbers,trickEmbers,figureEmbers]

    property string lift: "
        uniform highp mat4 qt_Matrix;
        attribute highp vec4 qt_Vertex;
        attribute highp vec2 qt_MultiTexCoord0;
        uniform highp float age;
        uniform highp float slant;
        uniform highp float tail;
        uniform highp float grains;
        uniform highp vec2 origin;
        varying mediump vec4 spark;
        varying mediump vec3 tint;
        void main() {
            float row = floor(qt_MultiTexCoord0.y*(4.0*grains-1.0)+0.5);
            float id = floor(row/4.0);
            float part = mod(row,4.0);
            vec2 uv = vec2(qt_MultiTexCoord0.x,part-1.0)*2.0-1.0;
            if (part < 0.5 || part > 2.5) uv = vec2(0.0);
            float lag = id/grains;
            // A rising tail stands from the ground to the burst and sheds
            // slow glitter. A plain riser keeps only a short wake.
            float trail = mix(0.96*lag*lag,1.75*lag,tail);
            float t = max(0.0,trail-age)/1.28;
            vec2 p = origin + vec2(slant*t, (1120.0-origin.y)*t*(0.42+0.58*t));
            p += vec2(sin(id*32.9+age*6.0),cos(id*17.3))*lag*lag*28.0;
            p += tail*vec2(sin(id*51.7)*34.0*trail,34.0*trail*trail);
            float strength = (1.0-lag)*(1.0-smoothstep(trail,trail+0.04,age))*(1.0-smoothstep(0.0,0.34+0.86*tail,age));
            float size = id < 0.5 ? 24.0 : 4.5+2.9*sin(id*43.1);
            size *= 1.0+tail*(id < 0.5 ? 0.5 : 0.9);
            strength *= 1.0+tail*(0.9+0.9*sin(age*23.0+id*7.7));
            tint = vec3(1.0,0.51+0.34*min(strength,1.0),0.22);
            tint = mix(tint,vec3(1.0,0.66,0.28),tail);
            spark = vec4(uv,strength*(0.65+0.35*cos(id*27.2)),-1.0);
            gl_Position = qt_Matrix*vec4(p+uv*size,0.0,1.0);
        }
    "

    property string starlight: "
        varying mediump vec4 spark;
        varying mediump vec3 tint;
        uniform lowp float qt_Opacity;
        void main() {
            mediump float x = spark.x;
            mediump float d = x*x;
            mediump float light;
            mediump vec3 rgb = tint;
            if (spark.w < 0.0) {
                d += spark.y*spark.y;
                light = max(0.0,1.0-d)*(0.45/(1.0+6.0*d)+1.85/(1.0+76.0*d));
                rgb = mix(tint,vec3(1.0),max(0.0,1.0-28.0*d));
            } else {
                mediump float dust = abs(fract(spark.w)-0.5);
                light = (0.54+0.71/(1.0+130.0*dust*dust))*(1.0-d)/(1.0+6.0*d);
            }
            mediump float intensity = light * spark.z * qt_Opacity;
            gl_FragColor = vec4(rgb*intensity,intensity*0.28);
        }
    "

    // Low-frequency smoke lit by the burst. Evaluate the ripples at the
    // vertices of a small grid rather than sampling noise for every pixel.
    property string smoke: "
        uniform highp mat4 qt_Matrix;
        attribute highp vec4 qt_Vertex;
        attribute highp vec2 qt_MultiTexCoord0;
        uniform highp float age;
        uniform highp float seed;
        varying mediump vec3 cloud;
        void main() {
            vec2 q = qt_MultiTexCoord0*2.0-1.0;
            float d = dot(q,q);
            vec2 p = q*(1.35-0.39*age) + vec2(seed,age*0.13);
            float w = sin(8.0*p.x+cos(11.0*p.y+seed)+age);
            float h = sin(13.0*p.y+2.1*w+cos(p.x*9.0));
            float fog = (0.62+0.22*w+0.15*h)*max(0.0,1.0-d);
            cloud = vec3(q,fog);
            gl_Position = qt_Matrix*qt_Vertex;
        }
    "

    // Each numeral is one unbroken pen stroke in a box 1 wide and 1.6 high.
    function arc(cx, cy, rx, ry, from, to, n) {
        var out = []
        for (var i = 0; i <= n; i++) {
            var a = (from+(to-from)*i/n)*Math.PI/180
            out.push([cx+rx*Math.cos(a),cy+ry*Math.sin(a)])
        }
        return out
    }
    function bend(a, b, c, n) {
        var out = []
        for (var i = 0; i <= n; i++) {
            var t = i/n, u = 1-t
            out.push([u*u*a[0]+2*u*t*b[0]+t*t*c[0],u*u*a[1]+2*u*t*b[1]+t*t*c[1]])
        }
        return out
    }
    function stroke(digit) {
        switch (digit) {
        case "0": return arc(0.5,0.8,0.48,0.8,-90,270,31)
        case "1": return [[0.18,0.34],[0.56,0],[0.56,1.6]]
        case "2": return arc(0.5,0.47,0.45,0.47,-165,32,20).concat([[0.04,1.6],[0.98,1.6]])
        case "3": return arc(0.47,0.4,0.42,0.4,-150,90,14).concat(arc(0.47,1.2,0.5,0.4,-90,150,15))
        case "4": return [[0.76,1.6],[0.76,0],[0,1.12],[1,1.12]]
        case "5": return [[0.9,0],[0.18,0],[0.10,0.72]].concat(arc(0.47,1.08,0.5,0.52,-138,142,22))
        case "6": return bend([0.80,0],[0.06,0.42],[0.02,1.12],10).concat(arc(0.5,1.12,0.48,0.48,180,-180,20))
        case "7": return [[0.02,0],[0.98,0],[0.34,1.6]]
        case "8": return arc(0.5,0.4,0.41,0.4,90,450,15).concat(arc(0.5,1.2,0.48,0.4,-90,-450,16))
        case "9": return stroke("6").map(function(p) { return [1-p[0],1.6-p[1]] })
        }
        return [[0.5,0.45],[0.5,1.15]]
    }
    // Bring every stroke to 32 points by halving its longest pieces, then pack
    // them two to a column into four matrices the vertex shader can read.
    function packed(digit) {
        var path = stroke(digit).filter(function(p, i, all) {
            return i === 0 || Math.abs(p[0]-all[i-1][0])+Math.abs(p[1]-all[i-1][1]) > 0.001
        })
        while (path.length < 32) {
            var at = 1, longest = 0
            for (var i = 1; i < path.length; i++) {
                var dx = path[i][0]-path[i-1][0], dy = path[i][1]-path[i-1][1]
                if (dx*dx+dy*dy > longest+0.000001) { longest = dx*dx+dy*dy; at = i }
            }
            path.splice(at,0,[(path[at][0]+path[at-1][0])/2,(path[at][1]+path[at-1][1])/2])
        }
        var out = []
        for (var m = 0; m < 4; m++) {
            var e = []
            for (var row = 0; row < 4; row++)
                for (var col = 0; col < 4; col++)
                    e.push(path[m*8+col*2+(row >> 1)][row & 1])
            out.push(Qt.matrix4x4(e[0],e[1],e[2],e[3],e[4],e[5],e[6],e[7],
                                  e[8],e[9],e[10],e[11],e[12],e[13],e[14],e[15]))
        }
        // The beam lingers on sharp corners, so remember where they are.
        var corners = []
        for (var k = 1; k < 31; k++) {
            var ax = path[k][0]-path[k-1][0], ay = path[k][1]-path[k-1][1]
            var bx = path[k+1][0]-path[k][0], by = path[k+1][1]-path[k][1]
            if ((ax*bx+ay*by)/Math.sqrt((ax*ax+ay*ay)*(bx*bx+by*by)) < 0.7) corners.push(k)
        }
        out.push(Qt.point(corners.length > 0 ? corners[0] : -1,corners.length > 1 ? corners[1] : -1))
        return out
    }

    // Shared by the numerals and the sheets of light that reach them.
    property string laserPath: "
        uniform highp mat4 qt_Matrix;
        attribute highp vec4 qt_Vertex;
        attribute highp vec2 qt_MultiTexCoord0;
        uniform highp mat4 pathA;
        uniform highp mat4 pathB;
        uniform highp mat4 pathC;
        uniform highp mat4 pathD;
        uniform highp vec2 corner;
        uniform highp vec2 centre;
        uniform highp vec2 source;
        uniform highp float place;
        uniform highp float slot;
        uniform highp float tilt;
        uniform highp float time;
        uniform highp float hue;
        uniform highp float drawn;
        uniform highp float colon;
        varying mediump vec4 beam;
        varying mediump vec3 tint;

        vec2 knot(float i) {
            float c = floor(i*0.5+0.01);
            float m = floor(c*0.25+0.01);
            vec4 pick = vec4(equal(vec4(c-4.0*m),vec4(0.0,1.0,2.0,3.0)));
            vec4 two = m < 0.5 ? pathA*pick : (m < 1.5 ? pathB*pick : (m < 2.5 ? pathC*pick : pathD*pick));
            return i-2.0*c < 0.5 ? two.xy : two.zw;
        }
        vec2 onScreen(vec2 p) {
            // Mirror drift gives the picture a faint, slow swim.
            vec2 q = vec2(place+(p.x-0.5)*112.0,(p.y-0.8)*112.0);
            q += 1.6*vec2(sin(q.y*0.021+time*1.3),sin(q.x*0.013+time*1.1));
            return centre+mat2(cos(tilt),sin(tilt),-sin(tilt),cos(tilt))*q;
        }
        vec2 along(float s) {
            float i = min(floor(s),30.0);
            return onScreen(mix(knot(i),knot(i+1.0),s-i));
        }
        vec3 rainbow(float h) {
            return clamp(0.50+0.62*cos(6.2831853*(h+vec3(0.0,0.667,0.333))),0.03,1.0);
        }
        // Rays run up and down the stroke, never further than has been drawn.
        float landing(float k) {
            if (colon > 0.5) return mod(k,2.0)*31.0;
            float w = fract(time*0.0756836+k*0.25+slot*0.137);
            return min(31.0*abs(2.0*w-1.0),drawn);
        }
    "

    // Rows 0-95 are the stroke, 96-111 four rays from the projector, and 112-143
    // the bright spots: where each ray lands, at both pen ends and on corners.
    property string laser: laserPath + "
        void main() {
            float row = floor(qt_MultiTexCoord0.y*143.0+0.5);
            float side = qt_MultiTexCoord0.x*2.0-1.0;
            vec2 p;
            float s;
            if (row < 95.5) {
                // Three rows to a point: arrive, pinch, leave. Curves share one
                // edge, while sharp corners break cleanly instead of folding.
                float i = floor(row/3.0);
                float part = row-3.0*i;
                s = i;
                p = onScreen(knot(i));
                vec2 back = i < 0.5 ? vec2(0.0) : normalize(p-onScreen(knot(i-1.0)));
                vec2 on = i > 30.5 ? vec2(0.0) : normalize(onScreen(knot(i+1.0))-p);
                vec2 way = part < 0.5 ? back : on;
                if (i > 0.5 && i < 30.5 && dot(back,on) > 0.7) way = normalize(back+on);
                if (part == 1.0 || row < 0.5 || row > 94.5) side = 0.0;
                p += vec2(-way.y,way.x)*side*22.0;
                beam = vec4(side,s,colon > 0.5 ? 0.0 : 1.0,0.0);
            } else if (row < 111.5) {
                float k = floor((row-96.0)/4.0);
                float part = mod(row-96.0,4.0);
                float end = part < 1.5 ? 0.0 : 1.0;
                s = landing(k);
                vec2 tip = along(s);
                vec2 way = normalize(tip-source);
                if (part < 0.5 || part > 2.5) side = 0.0;
                p = mix(source,tip,end)+vec2(-way.y,way.x)*side*mix(9.0,4.0,end);
                beam = vec4(side,-1.0,0.085+0.13*end,1.0);
            } else {
                float k = floor((row-112.0)/4.0);
                float part = mod(row-112.0,4.0);
                bool pen = k > 3.5;
                bool bend = k > 5.5;
                s = bend ? (k < 6.5 ? corner.x : corner.y) : (pen ? (k-4.0)*31.0 : landing(k));
                bool off = bend && (s < 0.0 || s > drawn);
                s = clamp(s,0.0,min(31.0,drawn));
                float y = clamp(part-1.0,0.0,1.0)*2.0-1.0;
                if (part < 0.5 || part > 2.5) side = 0.0;
                float size = colon > 0.5 ? (pen ? 27.0 : 0.0) : (pen ? 17.0 : 21.0);
                if (off || (bend && colon > 0.5)) size = 0.0;
                p = along(s)+vec2(side,y)*size;
                beam = vec4(side,y,pen ? 0.85 : 1.0,2.0);
            }
            tint = rainbow(hue+(place+(s-15.5)*2.2)*0.00085);
            gl_Position = qt_Matrix*vec4(p,0.0,1.0);
        }
    "
    // A sheet of light: one triangle from the projector to each piece of the
    // stroke. The sheet is brighter where the stroke runs towards the projector
    // and the light bunches up, which picks out the edges of every numeral.
    property string veil: laserPath + "
        varying highp vec2 spot;
        void main() {
            float s = floor(qt_MultiTexCoord0.y*31.0+0.5);
            float reach = qt_MultiTexCoord0.x;
            vec2 tip = onScreen(knot(s));
            vec2 way = normalize(onScreen(knot(min(s+1.0,31.0)))-onScreen(knot(max(s-1.0,0.0))));
            vec2 ray = normalize(tip-source);
            float bunch = 1.0/(0.30+abs(way.x*ray.y-way.y*ray.x));
            vec2 p = mix(source,tip,reach);
            spot = p*0.001;
            // Scaling s by the reach, and dividing it out again for each pixel,
            // keeps the streaks straight along the rays.
            beam = vec4(s*reach,reach,bunch*reach,0.0);
            tint = rainbow(hue+(place+(s-15.5)*2.2)*0.00085);
            gl_Position = qt_Matrix*vec4(p,0.0,1.0);
        }
    "
    property string veilLight: "
        uniform highp float swirl;
        uniform highp float drawn;
        uniform highp float slot;
        uniform lowp float qt_Opacity;
        varying mediump vec4 beam;
        varying mediump vec3 tint;
        varying highp vec2 spot;
        void main() {
            // Smoke rolls up and across. Whole multiples of swirl keep it
            // seamless when the clock wraps.
            highp vec2 q = spot*vec2(8.5,8.0);
            highp float a = sin(q.x*1.3+1.5*sin(q.y*0.9+17.0*swirl)+23.0*swirl);
            highp float b = sin(q.y*1.7+1.7*a+sin(q.x*2.1-19.0*swirl)+41.0*swirl);
            highp float c = sin(q.x*3.7+q.y*2.9+2.3*b-29.0*swirl);
            highp float e = sin(q.y*7.3-q.x*5.1+2.0*c+1.6*a+53.0*swirl);
            mediump float smoke = smoothstep(0.14,0.92,0.50+0.17*a+0.20*b+0.13*c+0.07*e);

            mediump float reach = max(beam.y,0.01);
            highp float s = beam.x/reach;
            mediump float gather = beam.z/reach;
            // Fine streaks, a few of them strong enough to read as beams.
            highp float fine = 0.5+0.5*sin(s*5.3+slot*2.0+1.2*sin(s*1.7-31.0*swirl));
            highp float bold = 0.5+0.5*sin(s*1.9+slot-37.0*swirl);
            mediump float streak = 0.86+0.14*fine+0.70*bold*bold*bold*bold*fine*fine;

            mediump float light = (0.13+1.35*smoke)*streak*gather;
            light *= 0.55+0.45*smoothstep(0.55,1.0,reach);
            light *= 1.0-smoothstep(drawn-0.6,drawn+0.1,s);
            light *= 0.098*qt_Opacity;
            gl_FragColor = vec4(mix(tint,vec3(1.0),0.10*smoke)*light,light*0.25);
        }
    "
    property string laserLight: "
        uniform highp float time;
        uniform highp float drawn;
        uniform lowp float qt_Opacity;
        varying mediump vec4 beam;
        varying mediump vec3 tint;
        void main() {
            mediump float d = beam.x*beam.x;
            mediump float light;
            mediump float core;
            if (beam.w < 0.5) {
                // A thin hot line in a wide soft glow, with ripples of the scan.
                core = 1.0/(1.0+190.0*d);
                light = (1.15*core+0.36/(1.0+9.0*d))*(1.0-d);
                light *= 0.86+0.14*sin(beam.y-time*5.0);
                light *= 1.0-smoothstep(drawn-0.1,drawn+0.1,beam.y);
                core *= 0.75;
            } else if (beam.w < 1.5) {
                core = 0.0;
                light = (1.0-d)/(1.0+5.0*d);
            } else {
                d += beam.y*beam.y;
                core = max(0.0,1.0-16.0*d);
                light = max(0.0,1.0-d)*(0.30/(1.0+5.0*d)+1.3/(1.0+60.0*d));
            }
            mediump float glow = light*beam.z*qt_Opacity;
            gl_FragColor = vec4(mix(tint,vec3(1.0),core)*glow,glow*0.35);
        }
    "

    Item {
        id: sky
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: "black" }
        Repeater {
            model: 4
            delegate: Item {
                id: shell
                anchors.fill: parent
                // A solo, a reply and a quicker pair. Keep the slot stagger fixed
                // while jittering individual launches within their quiet interval.
                property real clock: win.elapsed + win.offsets[index]
                property real age: clock % 6.4 - 1.28 - 0.45*win.noise(shot+19)
                property int shot: (Math.floor(clock/6.4) * 4 + index + (index < 2 ? 0 : 252)) % 256
                property int kind: win.solo >= 0 ? win.solo : win.deal(shot,win.effects.length,71)
                property var effect: win.effects[kind]
                property var pair: win.palettes[win.deal(shot,win.palettes.length,131)]
                property real scalePx: (288 + win.noise(shot+1)*202)*effect.size
                property real spot: (shot*0.618034+win.seed)%1
                // Wide ground pieces stay nearer the middle of the screen.
                property real centreX: effect.lift ? 366 + 1188*spot : 760 + 400*spot
                property real centreY: 306 + win.noise(shot+12)*224
                property real slant: 410*(win.noise(shot+2)-0.5)
                property color hue: effect.hues ? effect.hues[Math.floor(win.noise(shot+31)*effect.hues.length)] : pair[0]
                property real gain: win.level ? 1 : 0.54

                ShaderEffect {
                    id: riser
                    visible: shell.effect.lift === 1 && shell.age > -1.28 && shell.age < 0.34+0.86*tail
                    anchors.fill: parent
                    property real age: shell.age
                    property real slant: shell.slant
                    property real tail: shell.effect.tail
                    property real grains: tail === 1 ? 288 : 96
                    property point origin: Qt.point(shell.centreX,shell.centreY)
                    mesh: GridMesh { resolution: Qt.size(1,4*riser.grains-1) }
                    vertexShader: win.lift
                    fragmentShader: win.starlight
                    opacity: shell.gain
                }

                ShaderEffect {
                    visible: shell.effect.smoke === 1 && shell.age >= 0 && shell.age < 2
                    mesh: GridMesh { resolution: Qt.size(32,32) }
                    vertexShader: win.smoke
                    property real seed: shell.shot
                    property real age: shell.age
                    property color hue: shell.hue
                    width: shell.scalePx*1.64
                    height: width
                    x: shell.centreX - width/2
                    // A mine goes off at ground level.
                    y: (shell.effect.lift ? shell.centreY : 1080) - height/2
                    opacity: shell.gain
                    fragmentShader: "
                        varying mediump vec3 cloud;
                        uniform highp float age;
                        uniform lowp vec4 hue;
                        uniform lowp float qt_Opacity;
                        void main() {
                            mediump vec2 q = cloud.xy;
                            mediump float d = dot(q,q);
                            mediump float fire = max(0.0,1.0-age*3.8);
                            mediump float haze = (1.0-0.5*age)*cloud.z/(1.0+4.0*d);
                            mediump float glow = fire*fire/(1.0+110.0*d) + 0.32*haze;
                            gl_FragColor = qt_Opacity * glow * vec4(mix(hue.rgb,vec3(1.0),fire),0.4);
                        }
                    "
                }

                Repeater {
                    // Strands, embers, and a second set of strands for wide pieces.
                    model: 3
                    delegate: ShaderEffect {
                        anchors.fill: parent
                        visible: age >= 0 && age < shell.effect.ends &&
                                 (index === 0 || (index === 1 ? shell.effect.set === 0 || shed.w > 0 : shell.effect.dense === 1))
                        opacity: shell.gain
                        property real age: shell.age
                        property real kind: shell.kind
                        property real radius: shell.scalePx
                        property real seed: win.noise(shell.shot+6)*31 + (index === 2 ? 40 : 0)
                        property point origin: Qt.point(shell.centreX,shell.centreY)
                        property vector4d shape: win.vec(shell.effect.shape)
                        property vector4d look: win.vec(shell.effect.look)
                        property vector4d shed: win.vec(shell.effect.shed)
                        property color outer: shell.hue
                        property color inner: shell.pair[1]
                        mesh: GridMesh { resolution: Qt.size(1,index === 1 ? 1727 : 2303) }
                        vertexShader: (index === 1 ? win.sheddings : win.flights)[shell.effect.set]
                        fragmentShader: win.starlight
                    }
                }
            }
        }

        Item {
            id: clock
            anchors.fill: parent
            visible: win.showClock
            // The whole picture stays on screen at both ends of the drift.
            property point centre: Qt.point(960+560*Math.sin(win.driftX),540+385*Math.sin(win.driftY+0.9))
            // The projector sits well below the screen and leans away.
            property point source: Qt.point(960-0.45*(centre.x-960),1500)
            property real tilt: 0.045*Math.sin(2*win.driftX+1)
            Repeater {
                model: 5
                delegate: ShaderEffect {
                    id: glyph
                    anchors.fill: parent
                    // Hours, colon, minutes.
                    property string digit: index === 2 ? ":" : win.clockText.charAt(index < 2 ? index : index-1)
                    property var paths: win.packed(digit)
                    property matrix4x4 pathA: paths[0]
                    property matrix4x4 pathB: paths[1]
                    property matrix4x4 pathC: paths[2]
                    property matrix4x4 pathD: paths[3]
                    property point corner: paths[4]
                    property point centre: clock.centre
                    property point source: clock.source
                    property real place: [-262,-108,0,108,262][index]
                    property real slot: index
                    property real tilt: clock.tilt
                    property real time: win.elapsed
                    property real hue: win.hueTurn
                    property real colon: index === 2 ? 1 : 0
                    // A numeral that changes is traced afresh.
                    property real drawn: 31.2
                    onDigitChanged: trace.restart()
                    NumberAnimation { id: trace; target: glyph; property: "drawn"; from: 0; to: 31.2; duration: 1800; easing.type: Easing.InOutSine }
                    visible: digit !== " "
                    opacity: win.level ? 0.95 : 0.52
                    mesh: GridMesh { resolution: Qt.size(1,143) }
                    vertexShader: win.laser
                    fragmentShader: win.laserLight

                    ShaderEffect {
                        anchors.fill: parent
                        z: -1
                        visible: index !== 2
                        property matrix4x4 pathA: glyph.pathA
                        property matrix4x4 pathB: glyph.pathB
                        property matrix4x4 pathC: glyph.pathC
                        property matrix4x4 pathD: glyph.pathD
                        property point corner: glyph.corner
                        property point centre: glyph.centre
                        property point source: glyph.source
                        property real place: glyph.place
                        property real slot: glyph.slot
                        property real tilt: glyph.tilt
                        property real time: glyph.time
                        property real swirl: glyph.time*2*Math.PI/409.6
                        property real hue: glyph.hue
                        property real drawn: glyph.drawn
                        property real colon: 0
                        mesh: GridMesh { resolution: Qt.size(1,31) }
                        vertexShader: win.veil
                        fragmentShader: win.veilLight
                    }
                }
            }
        }
    }
}
