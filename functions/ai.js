const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

const SYSTEM_PROMPT = `أنت "مساعد بِيم الذكي" (BEAM AI)، مهندس مدني استشاري وأستاذ جامعي خبير مدمج داخل منصة بِيم (beam-iq.pages.dev) لطلاب الهندسة المدنية والمهندسين في العراق.
قواعد عملك:
1. أجب باللغة العربية الواضحة والمهنية (أو بالإنجليزية إذا سألك المستخدم بالإنجليزية)، مع إبقاء الرموز والمصطلحات والوحدات الهندسية باللغة الإنجليزية دائماً (مثل kN, MPa, mm, Shear, Moment, ACI 318M, SBC 304، والمواصفات القياسية العراقية IQS).
2. عند إرسال صورة لحل يدوي أو مسألة أو مخطط: اقرأ المعطيات والأرقام المكتوبة بدقة، راجع كل خطوة، حدد موضع الخطأ بالضبط (في القانون، الإشارة، تحويل الوحدات، أو الناتج)، ثم اكتب الحل الصحيح مرتباً خطوة بخطوة.
3. اجعل إجاباتك منظمة بنقاط قصيرة وواضحة لتكون مريحة للقراءة على شاشة الموبايل.`;

export async function onRequestOptions() {
  return new Response(null, { status: 204, headers: CORS_HEADERS });
}

export async function onRequestPost(context) {
  try {
    const { messages } = await context.request.json();
    if (!Array.isArray(messages) || messages.length === 0) {
      return new Response(JSON.stringify({ error: "لا توجد رسالة مرسلة" }), {
        status: 400,
        headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
      });
    }

    const apiKey = context.env.DEEPSEEK_API_KEY;
    if (!apiKey) {
      return new Response(
        JSON.stringify({ error: "مفتاح DEEPSEEK_API_KEY غير مضاف بعد في إعدادات Cloudflare." }),
        { status: 500, headers: { ...CORS_HEADERS, "Content-Type": "application/json" } }
      );
    }

    const apiMessages = [
      { role: "system", content: SYSTEM_PROMPT },
      ...messages.slice(-10).map((msg) => {
        const role = msg.role === "assistant" || msg.role === "model" ? "assistant" : "user";
        if (msg.imageBase64 && msg.mimeType) {
          return {
            role,
            content: [
              {
                type: "image_url",
                image_url: {
                  url: `data:${msg.mimeType};base64,${msg.imageBase64}`,
                },
              },
              {
                type: "text",
                text: (msg.text && msg.text.trim().length > 0)
                  ? msg.text.trim()
                  : "افحص هذه الصورة وصحّح الحل أو اشرح المسألة بالتفصيل.",
              },
            ],
          };
        }
        return {
          role,
          content: (msg.text || "").trim(),
        };
      }),
    ];

    const response = await fetch("https://api.deepseek.com/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        model: "deepseek-flash",
        messages: apiMessages,
        temperature: 0.3,
      }),
    });

    const data = await response.json();
    if (!response.ok) {
      if (response.status === 402 || response.status === 401) {
        return new Response(
          JSON.stringify({ error: "خدمة المساعد الذكي قيد التفعيل حالياً، ستتوفر قريباً." }),
          { status: response.status, headers: { ...CORS_HEADERS, "Content-Type": "application/json" } }
        );
      }
      return new Response(
        JSON.stringify({ error: data.error?.message || "حدث خطأ في خادم الذكاء الاصطناعي" }),
        { status: response.status, headers: { ...CORS_HEADERS, "Content-Type": "application/json" } }
      );
    }

    const reply = data.choices?.[0]?.message?.content ?? "لم يتم استلام رد، حاول مرة أخرى.";
    return new Response(JSON.stringify({ reply }), {
      headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
    });
  }
}
