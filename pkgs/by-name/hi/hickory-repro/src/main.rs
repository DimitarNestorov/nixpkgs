use hickory_resolver::{config::LookupIpStrategy, TokioResolver};

#[tokio::main]
async fn main() {
    let mut builder = TokioResolver::builder_tokio()
        .expect("Failed to create a DNS resolver");
    builder.options_mut().ip_strategy = LookupIpStrategy::Ipv4AndIpv6;
    let resolver = builder.build().expect("Failed to build a DNS resolver");

    let host = std::env::args()
        .nth(1)
        .unwrap_or_else(|| "example.com".to_owned());
    let addresses = resolver.lookup_ip(&host).await.expect("DNS lookup failed");
    for address in addresses.iter() {
        println!("{address}");
    }
}
