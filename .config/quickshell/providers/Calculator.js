// Only parse numbers, operators and named functions. Input is never executable code.
const functions = {
    sqrt: Math.sqrt, cbrt: Math.cbrt, abs: Math.abs, round: Math.round,
    floor: Math.floor, ceil: Math.ceil, sin: Math.sin, cos: Math.cos,
    tan: Math.tan, asin: Math.asin, acos: Math.acos, atan: Math.atan,
    ln: Math.log, log: Math.log10, exp: Math.exp
};

const units = [
    { B: 1, KB: 1000, MB: 1e6, GB: 1e9, TB: 1e12, KiB: 1024, MiB: 1024 ** 2, GiB: 1024 ** 3, TiB: 1024 ** 4 },
    { ms: 0.001, s: 1, min: 60, h: 3600, d: 86400 },
    { Hz: 1, kHz: 1000, MHz: 1e6, GHz: 1e9 },
    { mm: 0.001, cm: 0.01, m: 1, km: 1000, in: 0.0254, ft: 0.3048, mi: 1609.344 }
];

function unit(name) {
    for (const group of units) {
        const key = Object.keys(group).find(k => k.toLowerCase() === name.toLowerCase());
        if (key)
            return { group, key, factor: group[key] };
    }
    throw new Error("Unknown unit");
}

function calculate(input) {
    if (input.length > 256)
        throw new Error("Expression too long");
    const tokens = input.toLowerCase().match(/0x[0-9a-f]+|(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?|[a-z]+|\S/g) || [];
    let index = 0;

    function take(token) {
        if (tokens[index] !== token)
            return false;
        ++index;
        return true;
    }

    function atom() {
        if (take("pi") || take("\u03c0")) return Math.PI;
        if (take("e")) return Math.E;
        const name = tokens[index];
        if (Object.prototype.hasOwnProperty.call(functions, name)) {
            ++index;
            if (tokens[index] !== "(")
                throw new Error("Use parentheses for functions");
        }
        if (take("(")) {
            const value = sum();
            if (!take(")"))
                throw new Error("Missing closing parenthesis");
            return name === "(" ? value : functions[name](value);
        }
        const value = Number(tokens[index++]);
        if (!Number.isFinite(value))
            throw new Error("Enter a number or function");
        return value;
    }

    function power() {
        if (take("-")) return -power();
        if (take("+")) return power();
        let value = atom();
        if (take("%")) value /= 100;
        return take("^") ? Math.pow(value, power()) : value;
    }

    function product() {
        let value = power();
        while (true) {
            if (take("*")) value *= power();
            else if (take("/")) value /= power();
            else return value;
        }
    }

    function sum() {
        let value = product();
        while (true) {
            if (take("+")) value += product();
            else if (take("-")) value -= product();
            else return value;
        }
    }

    let result = sum();
    let suffix = "";
    if (tokens[index + 1] === "to" && tokens[index + 2]) {
        const from = unit(tokens[index]);
        const to = unit(tokens[index + 2]);
        index += 3;
        result *= from.factor;
        if (from.group !== to.group) {
            // A refresh frequency and its frame duration are reciprocals.
            if (!(from.group.Hz && to.group.s || from.group.s && to.group.Hz))
                throw new Error("Incompatible units");
            result = 1 / result;
        }
        result /= to.factor;
        suffix = " " + to.key;
    }
    if (index !== tokens.length)
        throw new Error("Check the expression or conversion");
    if (!Number.isFinite(result))
        throw new Error("No finite real result");
    return String(Number.isInteger(result) ? result : Number(result.toPrecision(15))) + suffix;
}
