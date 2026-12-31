using System.Collections.Generic;
using System.Linq;

namespace NunMP
{
    static class Util
    {
        // string.Join(string, IEnumerable<string>) doesn't exist on .NET 3.5 (the 1.1.6 build).
        public static string Join(string sep, IEnumerable<string> parts) => string.Join(sep, parts.ToArray());
    }
}
