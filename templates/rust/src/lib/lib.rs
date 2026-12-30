#[must_use]
pub fn greeting() -> &'static str {
    "Hello from sampleapp!"
}

#[cfg(test)]
mod tests {
    #[test]
    fn greeting_uses_package_name() {
        assert_eq!(
            super::greeting(),
            concat!("Hello from ", env!("CARGO_PKG_NAME"), "!")
        );
    }
}
