// Fireworks. One clock drives four overlapping shells. The GPU reconstructs
// each trail from the star's flight, so there is no particle history to store.
//
// To add an effect: append a row to `effects`, then give its number a shape in
// `aerial` (anything that bursts from a shell) or `ground` (anything else).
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

    // Parameters stay fixed from lift to burnout, including across the clock wrap.
    function noise(n) {
        var v = Math.sin(n * 137.493 + seed) * 43758.545
        return v - Math.floor(v)
    }

    property var offsets: [1.95, 0.34, 4.87, 3.95]
    // Set to a row number of `effects` to fire only that one. -1 plays them all.
    property int solo: -1

    // set    which programs draw it: 0 classic, 1 aerial, 2 ground
    // ends   seconds after the burst when the last spark is out. Keep below 4.6,
    //        the shortest gap before a slot is reused.
    // size   scale of the shell        lift  1 when a shell climbs to the burst
    // tail   0 thin riser, 1 full rising tail         smoke 1 for flash and haze
    // hue    fixed colour, otherwise one is drawn from `colours`
    // shape  star life, trail length (s), air drag, falling speed (radii/s)
    // look   trail width, head size, trail brightness, glitter
    // shed   first ember (s), shedding period, ember life, ember size.
    //        A size of 0 means no embers.
    property var effects: [
        { name: "Peony",         set: 0, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1 },
        { name: "Rings",         set: 0, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1 },
        { name: "Hanging branch", set: 0, ends: 4.2, size: 1.0, lift: 1, tail: 0, smoke: 1, hue: "#ffb34e" },
        { name: "Spokes",        set: 0, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1 },
        { name: "Brocade",       set: 1, ends: 4.4, size: 1.05, lift: 1, tail: 0.6, smoke: 1, hue: "#ffbe5c",
          shape: [3.8,1.75,2.1,0.34], look: [1.25,0.75,1.25,1.0], shed: [0.5,2.6,1.1,5.0] },
        { name: "Chrysanthemum", set: 1, ends: 3.2, size: 1.05, lift: 1, tail: 0, smoke: 1,
          shape: [2.7,1.35,1.9,0.10], look: [1.15,0.95,1.35,0.0], shed: [0.9,1.2,0.7,3.2] },
        { name: "Pearls",        set: 2, ends: 4.5, size: 1.0, lift: 0, tail: 0, smoke: 0,
          shape: [1.9,0.13,1.0,0.0], look: [1.0,1.0,0.5,0.0], shed: [0,0,0,0] },
        { name: "Dragon eggs",   set: 1, ends: 3.2, size: 0.95, lift: 1, tail: 0, smoke: 1, hue: "#ffa040",
          shape: [2.8,0.45,1.5,0.16], look: [0.8,0.6,0.5,0.0], shed: [0,0.6,0.20,15.0] },
        { name: "Waterfall",     set: 2, ends: 4.5, size: 1.0, lift: 0, tail: 0, smoke: 0, hue: "#ffe2b0",
          shape: [1.5,0.62,0.0,0.0], look: [1.15,0.9,1.9,0.0], shed: [0,3.0,1.35,6.2] },
        { name: "Pistil",        set: 1, ends: 3.0, size: 1.0, lift: 1, tail: 0, smoke: 1,
          shape: [2.5,0.5,1.9,0.12], look: [1.0,1.15,0.8,0.0], shed: [0,0,0,0] },
        { name: "Rising tail",   set: 1, ends: 3.7, size: 1.0, lift: 1, tail: 1, smoke: 1, hue: "#ffb650",
          shape: [3.0,1.3,1.7,0.42], look: [1.9,1.2,1.0,0.5], shed: [0.2,2.0,1.0,4.8] },
        { name: "Strobe",        set: 1, ends: 4.5, size: 0.95, lift: 1, tail: 0, smoke: 1, hue: "#dfe9ff",
          shape: [3.9,0.35,2.4,0.10], look: [0.7,1.0,0.35,0.0], shed: [0,0,0,0] },
        { name: "Tourbillion",   set: 2, ends: 3.9, size: 1.0, lift: 1, tail: 0, smoke: 1, hue: "#ffe0a8",
          shape: [3.3,1.0,1.15,0.0], look: [1.15,1.2,1.35,0.0], shed: [0.15,2.9,0.75,6.5] },
        { name: "Willow",        set: 1, ends: 4.6, size: 0.95, lift: 1, tail: 0.3, smoke: 1, hue: "#e8a24a",
          shape: [4.0,2.3,2.3,0.52], look: [0.85,0.45,1.15,0.35], shed: [0.8,2.6,0.9,3.6] }
    ]

    // Deal the effects like a shuffled deck, so each one appears once in every
    // fourteen shots. Any step that shares no factor with the deck size works.
    function deal(shot) {
        if (solo >= 0) return solo
        var hand = Math.floor(shot/14)
        var step = [3,5,9,11][Math.floor(noise(hand+71)*4)]
        return (Math.floor(noise(hand+43)*14) + step*(shot%14)) % 14
    }
    function vec(list) {
        return list ? Qt.vector4d(list[0],list[1],list[2],list[3]) : Qt.vector4d(0,0,0,0)
    }

    // Shell colours paired with a contrasting centre.
    property var colours: [
        "#ff4259", "#ffc061", "#57bfff", "#ff79af", "#71ffca", "#c58aff", "#ffd780", "#68ecff"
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
                tint = mix(vec3(1.0,0.56,0.17),vec3(1.0,0.86,0.50),hash.x);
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
                tint = mix(vec3(1.0,0.58,0.18),vec3(1.0,0.84,0.46),hash.y);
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
                // Charcoal cools from amber to deep red down the branch.
                tint = mix(vec3(0.95,0.27,0.05),vec3(1.0,0.74,0.34),u*(1.0-0.45*age/life));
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
            float sag = 46.0*(1.0-4.0*(x-0.5)*(x-0.5));
            return vec2(origin.x+(x-0.5)*radius*3.1+sway,
                        origin.y-90.0+sag+(70.0+80.0*hash.x)*t+235.0*t*t);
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
                tint = mix(vec3(1.0,0.97,0.90),vec3(1.0,0.66,0.28),smoothstep(0.1,1.2,s));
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
                tint = mix(vec3(1.0,0.97,0.88),vec3(1.0,0.55,0.18),smoothstep(0.05,0.9,lag));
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
                tint = mix(vec3(1.0,0.95,0.84),vec3(1.0,0.62,0.24),t/shed.z);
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
                tint = vec3(1.0,0.78,0.42);
            }
            float glint = 0.5+0.5*cos(28.0*t+drift.y*31.0);
            float glow = (1.0-smoothstep(0.2,1.0,t/shed.z))*(0.3+0.9*glint*glint);
            spark = vec4(uv,glow,-1.0);
            gl_Position = qt_Matrix*vec4(p+uv*shed.w*(0.6+0.8*drift.z),0.0,1.0);
        }
    "

    property var flights: [flight,aerialFlight,groundFlight]
    property var sheddings: [embers,aerialEmbers,groundEmbers]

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
                property int kind: win.deal(shot)
                property var effect: win.effects[kind]
                property int colourIndex: Math.floor(win.noise(shot+31)*8)
                property real scalePx: (288 + win.noise(shot+1)*202)*effect.size
                property real spot: (shot*0.618034+win.seed)%1
                // Wide ground pieces stay nearer the middle of the screen.
                property real centreX: effect.lift ? 366 + 1188*spot : 760 + 400*spot
                property real centreY: 306 + win.noise(shot+12)*224
                property real slant: 410*(win.noise(shot+2)-0.5)
                property color hue: effect.hue || win.colours[colourIndex]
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
                    y: shell.centreY - height/2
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
                    model: 2
                    delegate: ShaderEffect {
                        anchors.fill: parent
                        visible: age >= 0 && age < shell.effect.ends &&
                                 (index === 0 || shell.effect.set === 0 || shed.w > 0)
                        opacity: shell.gain
                        property real age: shell.age
                        property real kind: shell.kind
                        property real radius: shell.scalePx
                        property real seed: win.noise(shell.shot+6)*31
                        property point origin: Qt.point(shell.centreX,shell.centreY)
                        property vector4d shape: win.vec(shell.effect.shape)
                        property vector4d look: win.vec(shell.effect.look)
                        property vector4d shed: win.vec(shell.effect.shed)
                        property color outer: shell.hue
                        property color inner: win.colours[(shell.colourIndex+3)%8]
                        mesh: GridMesh { resolution: Qt.size(1,index === 0 ? 2303 : 1727) }
                        vertexShader: (index === 0 ? win.flights : win.sheddings)[shell.effect.set]
                        fragmentShader: win.starlight
                    }
                }
            }
        }
    }
}
